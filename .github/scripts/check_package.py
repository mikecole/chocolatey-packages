#!/usr/bin/env python3
"""Checks the files of packages in this repository, without installing anything.

  check_package.py kimi maa            check these packages
  check_package.py --changed           check the packages that differ from origin/master
  check_package.py --links kimi        also check that the links in the nuspec load
  check_package.py --all               check every package

It needs only Python 3.9 or later, and takes a second or so without --links. Errors make it exit with 1;
warnings don't. What Chocolatey only recommends (a "guideline") is an error in a new package, and a warning
in one that is on origin/master already. .claude/settings.json runs it with --hook after Claude edits a package, the
"Check package files" workflow runs it on pull requests, and "Test package" runs it before the install.
Things that need Windows, such as what an uninstall leaves behind, are in Test-Package.ps1.
"""
import argparse
import json
import os
import re
import socket
import subprocess
import sys
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

FOLDERS = ('automatic', 'manual')
REPO_URL = 'https://github.com/mikecole/chocolatey-packages'
ICON = re.compile(r'https://cdn\.jsdelivr\.net/gh/mikecole/chocolatey-packages@([0-9a-f]{40})/(icons/[^?#]+)')
EMAIL = re.compile(r'(?<![\w.+/@-])[\w.+-]+@[\w-]+(?:\.[\w-]+)*\.[a-z]{2,}\b', re.I)
URL = re.compile(r'https?://[^\s<>"\'`\]]+', re.I)
# Links that can't load for the validator, whatever the network
LOCAL_URL = re.compile(r'https?://(localhost|127\.|0\.0\.0\.0|\[?::1|([\w-]+\.)*example\.(com|org|net)\b)', re.I)
# The commands of the chocolatey-core extension that Chocolatey itself doesn't have
CORE_COMMANDS = re.compile(r'\b(Get-PackageCacheLocation|Get-AppInstallLocation|Get-AvailableDriveLetter|'
                           r'Get-EffectiveProxy|Get-WebContent|Register-Application|Remove-Process)\b', re.I)

# A version number that is written out in a script, such as [version] '1.2.3'
WRITTEN_VERSION = re.compile(r'''\[version\]\s*(['"])(\d+(?:\.\d+)+)\1''', re.I)
# The keys of au_SearchReplace: "pattern" = "replacement"
REPLACED = re.compile(r'''(?m)^\s*(?:"((?:[^"`]|`.|"")+)"|'((?:[^']|'')+)')\s*=\s*["'(]''')


class Report:
    def __init__(self, package, new=False):
        self.package, self.errors, self.warnings, self.unchecked = package, [], [], []
        self.guidelines = self.errors if new else self.warnings


def git(root, *args):
    result = subprocess.run(['git', '-C', str(root), *args], capture_output=True, text=True, encoding='utf-8')
    return result.stdout if result.returncode == 0 else None


def find_root(start):
    top = git(start, 'rev-parse', '--show-toplevel')
    return Path(top.strip()) if top else None


def package_folder(root, package):
    for folder in FOLDERS:
        if (root / folder / package).is_dir():
            return root / folder / package
    return None


def folder_name(root, package):
    """The package's name as its folder spells it, e.g. XnView for xnview"""
    names = [p.name for f in FOLDERS if (root / f).is_dir() for p in (root / f).iterdir() if p.is_dir()]
    return next((n for n in names if n.lower() == package.lower()), package)


def link_targets(text):
    for url in URL.findall(text):
        url = url.rstrip('.,;:!?*')
        while url.endswith(')') and url.count(')') > url.count('('):
            url = url[:-1].rstrip('.,;:!?*')
        yield url


def check_nuspec(root, folder, report):
    package = folder.name
    path = folder / f'{package}.nuspec'
    if not path.exists():
        found = sorted(p.name for p in folder.glob('*.nuspec'))
        if found:
            report.errors.append(f'the nuspec is called {found[0]}, not {package}.nuspec')
        return None
    data = path.read_bytes()
    try:
        text = data.decode('utf-8-sig')
        tree = ET.fromstring(text.encode('utf-8'))
    except (UnicodeDecodeError, ET.ParseError) as problem:
        report.errors.append(f'{path.name} is not valid UTF-8 XML: {problem}')
        return None

    lines = text.splitlines()
    if not re.search(r'encoding="utf-8"', lines[0], re.I):
        report.errors.append('the first line of the nuspec has no encoding="utf-8"')
    if len(lines) < 2 or '\u03a9' not in lines[1]:
        report.errors.append('the second line of the nuspec is not the UTF-8 test comment (with the \u03a9)')

    metadata = next((e for e in tree if e.tag.endswith('metadata')), None)
    if metadata is None:
        report.errors.append('the nuspec has no metadata')
        return None
    fields = {e.tag.split('}')[-1]: (e.text or '').strip() for e in metadata}
    get = lambda name: fields.get(name, '')

    if get('id') != package:
        report.errors.append(f'the id is "{get("id")}", but the folder is "{package}"')
    for name in ('version', 'title', 'authors', 'projectUrl', 'description', 'summary', 'tags', 'packageSourceUrl', 'releaseNotes'):
        if not get(name):
            (report.warnings if name in ('releaseNotes', 'summary') else report.errors).append(f'{name} is missing')
    if get('title') and get('title').lower() == package.lower():
        report.guidelines.append('the title is the same as the id')
    same = lambda a, b: a and b and a.rstrip('/').lower() == b.rstrip('/').lower()
    if not get('licenseUrl'):
        report.warnings.append('licenseUrl is missing')
    elif same(get('licenseUrl'), get('projectUrl')):
        report.guidelines.append('licenseUrl is the same as projectUrl')
    if same(get('projectSourceUrl'), get('projectUrl')):
        report.guidelines.append('projectSourceUrl is the same as projectUrl; leave it out')
    if ',' in get('tags'):
        report.errors.append('the tags have commas; separate them with spaces')
    if len(get('description')) > 4000:
        report.errors.append(f'the description has {len(get("description"))} characters; the gallery allows 4000')

    icon = get('iconUrl')
    if not icon:
        report.warnings.append('no iconUrl; fine only if the project has no icon')
    else:
        match = ICON.fullmatch(icon)
        if not match:
            report.guidelines.append('iconUrl is not a cdn.jsdelivr.net link to icons/ in this repository at a full commit SHA')
        elif git(root, 'cat-file', '-e', f'{match[1]}^{{commit}}') is not None and \
                git(root, 'cat-file', '-e', f'{match[1]}:{match[2]}') is None:
            report.errors.append(f'{match[2]} is not in commit {match[1][:8]}, which iconUrl points to')

    for value in sorted(set(EMAIL.findall(re.sub(URL, ' ', text)))):
        report.errors.append(f'email address in the nuspec: {value} (the gallery rejects them, examples too)')
    for url in sorted(set(link_targets(text))):
        if LOCAL_URL.match(url):
            report.guidelines.append(f'link that can\'t load: {url} (write it without http://)')

    dependencies = {}
    for element in metadata.iter():
        if element.tag.endswith('}dependency') or element.tag == 'dependency':
            dependencies[element.get('id', '').lower()] = element.get('version')
            if not element.get('version'):
                report.errors.append(f'the dependency {element.get("id")} has no minimum version')
    return text, dependencies


def check_scripts(folder, dependencies, report):
    install = ''
    for path in sorted(folder.rglob('*.ps1')):
        data = path.read_bytes()
        name = path.relative_to(folder).as_posix()
        for number, line in enumerate(data.removeprefix(b'\xef\xbb\xbf').splitlines(), 1):
            if not line.isascii():
                report.errors.append(f'{name}:{number} has characters that aren\'t ASCII')
                break
        text = data.decode('utf-8', 'replace')
        code = re.sub(r'(?m)^\s*#.*$', '', text)
        if path.name.lower() == 'chocolateyinstall.ps1':
            install = code
        if path.name.lower() != 'update.ps1' and 'chocolatey-core.extension' not in dependencies:
            defined = {f.lower() for f in re.findall(r'\bfunction\s+(?:\w+:)?([\w-]+)', code, re.I)}
            for command in sorted({c for c in CORE_COMMANDS.findall(code) if c.lower() not in defined}):
                report.errors.append(f'{name} uses {command}, but the package doesn\'t depend on chocolatey-core.extension')

    update = folder / 'update.ps1'
    if update.exists():
        code = re.sub(r'(?m)^\s*#.*$', '', update.read_text(encoding='utf-8', errors='replace'))
        checksum_for = re.search(r'(?im)^\s*update(?:-package)?\b.*-ChecksumFor\s+[\'"]?(\w+)', code)
        packed = re.search(r'Get-ChocolateyWebFile|Install-ChocolateyZipPackage', install) and re.search(r'FileFullPath', install, re.I)
        if packed and (not checksum_for or checksum_for[1].lower() != 'none') and 'Get-ChocolateyWebFile' in install:
            report.errors.append('update.ps1 lets AU get the checksum by running the install script, which leaves the '
                                 'download in the package; use -ChecksumFor none and Get-RemoteChecksum')

        check_installed_version(install, code, package_version(folder), report)


def package_version(folder):
    nuspec = next(iter(folder.glob('*.nuspec')), None)
    found = nuspec and re.search(r'<version>\s*(\d+(?:\.\d+)*)', nuspec.read_text(encoding='utf-8', errors='replace'))
    return found[1] if found else ''


def check_installed_version(install, update, version, report):
    """An install script that compares the installed app with the package's version needs a new version at each update.
    Otherwise it takes the old app for the new one, and the package skips its own upgrade."""
    patterns = []
    for double, single in REPLACED.findall(update):
        pattern = re.sub(r'`(.)', r'\1', double).replace('""', '"') if double else single.replace("''", "'")
        try:
            patterns.append(re.compile(pattern.replace('(?<', '(?P<').replace('(?P<=', '(?<=').replace('(?P<!', '(?<!'), re.I))
        except re.error:
            return  # a pattern that only .NET understands, so what it replaces isn't known
    for line in install.splitlines():
        for written in WRITTEN_VERSION.finditer(line):
            compared = re.search(r'\$installed\s+-g[et]\s*$', line[:written.start()], re.I)
            if not compared and written[2] != version:
                continue
            if not any(m.start() < written.end(2) and m.end() > written.start(2) for p in patterns for m in p.finditer(line)):
                report.errors.append(f'chocolateyInstall.ps1 compares with version {written[2]}, but update.ps1 doesn\'t '
                                     'change that, so the package would skip its own upgrade')


def check_links(root, text, report):
    urls = [u for u in sorted(set(link_targets(text))) if 'schemas.microsoft.com' not in u and not LOCAL_URL.match(u)]
    todo = []
    for url in urls:
        own = re.fullmatch(re.escape(REPO_URL) + r'/(?:tree|blob)/master/([^?#]+)', url)
        if own:   # Not on master before the merge, so look at the files here
            if not (root / own[1]).exists():
                report.errors.append(f'link to a path that is not in this repository: {url}')
        else:
            todo.append(url)
    with ThreadPoolExecutor(8) as pool:
        for url, (state, detail) in zip(todo, pool.map(load, todo)):
            if state == 'broken':
                in_field = re.search(r'<\w+Url>\s*' + re.escape(url) + r'\s*<', text)
                (report.errors if in_field else report.guidelines).append(f'link that doesn\'t load ({detail}): {url}')
            elif state == 'unknown':
                report.unchecked.append(f'{url} ({detail})')


def load(url):
    """'ok', 'broken' only if the server says that the page is gone, or 'unknown' if it can't be told from here."""
    request = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)', 'Accept': '*/*'})
    detail = ''
    for _ in range(2):
        try:
            with urllib.request.urlopen(request, timeout=15) as response:
                response.read(1)
                return 'ok', ''
        except urllib.error.HTTPError as problem:
            if problem.code in (404, 410):
                return 'broken', f'HTTP {problem.code}'
            detail = f'HTTP {problem.code}'
            if problem.code < 500:
                break
        except Exception as problem:
            reason = getattr(problem, 'reason', problem)
            if isinstance(reason, socket.gaierror) and reason.errno == socket.EAI_NONAME:
                return 'broken', 'no such host'
            detail = str(reason) or type(problem).__name__
            if 'Tunnel connection failed' in detail:
                return 'unknown', 'blocked by this machine\'s network settings'
    return 'unknown', detail


def changed_packages(root, base):
    start = git(root, 'merge-base', base, 'HEAD')
    if start is None:
        return []
    names = (git(root, 'diff', '--name-only', '-z', start.strip()) or '').split('\0')
    names += (git(root, 'ls-files', '--others', '--exclude-standard', '-z') or '').split('\0')
    parts = {tuple(n.split('/')[:2]) for n in names if n.count('/') >= 2 and n.split('/')[0] in FOLDERS}
    return sorted(p for f, p in parts if (root / f / p).is_dir())


def check_pull_request(root, base, title, packages, reports):
    """New packages are only pushed if the merge commit has [PUSH <id>]: the PR's title, or its only commit's message."""
    start = (git(root, 'merge-base', base, 'HEAD') or '').strip()
    messages = [m for m in (git(root, 'log', '--no-merges', '--format=%B%x00', f'{start}..HEAD') or '').split('\0') if m.strip()]
    pushed = lambda text: (re.search(r'\[PUSH ([A-Za-z0-9][^\]]*)\]', text) or ['', ''])[1].split(' ')
    for package in packages:
        problems = reports[package].errors if is_new(root, package, start) else reports[package].warnings
        if package not in pushed(title):
            problems.append(f'the PR title has no [PUSH {package}], so merging won\'t publish the package')
        elif len(messages) == 1 and package not in pushed(messages[0]):
            problems.append(f'the only commit has no [PUSH {package}] in its message, and a squash merge uses that message')


def is_new(root, package, base):
    """Whether the package isn't on the base branch yet. If that can't be told, it counts as published."""
    if git(root, 'rev-parse', '--verify', '-q', f'{base}^{{commit}}') is None:
        return False
    return all(git(root, 'cat-file', '-e', f'{base}:{f}/{package}/{package}.nuspec') is None for f in FOLDERS)


def check(root, package, links=False, base='origin/master'):
    report = Report(package, is_new(root, package, base))
    folder = package_folder(root, package)
    if not folder:
        report.errors.append('there is no such package folder')
        return report
    result = check_nuspec(root, folder, report)
    check_scripts(folder, result[1] if result else {}, report)
    if not (root / 'screenshots' / f'{package}.png').exists():
        report.warnings.append(f'no screenshots/{package}.png')
    if result and links:
        check_links(root, result[0], report)
    return report


def run_hook():
    """After a tool call by Claude: checks the package it edited, or what it commits. Exit code 2 shows Claude the errors."""
    try:
        event = json.load(sys.stdin)
    except ValueError:
        return 0
    tool = event.get('tool_input') or {}
    packages = []
    if tool.get('file_path'):
        path = Path(event.get('cwd') or '.', tool['file_path']).resolve()
        root = find_root(path.parent) if path.parent.is_dir() else None
        if root and path.is_relative_to(root.resolve()):
            parts = path.relative_to(root.resolve()).parts
            if len(parts) > 2 and parts[0] in FOLDERS:
                packages = [parts[1]]
    elif re.search(r'\bgit\b[^|;&\n]*\b(commit|push)\b', tool.get('command') or ''):
        root = find_root(event.get('cwd') or '.')
        packages = changed_packages(root, 'origin/master') if root else []
    reports = [r for r in (check(root, p) for p in packages) if r.errors]
    for report in reports:
        print(f'check_package.py found problems in {report.package}:', *(f'- {e}' for e in report.errors), sep='\n', file=sys.stderr)
    return 2 if reports else 0


def main():
    parser = argparse.ArgumentParser(description='Checks the files of packages in this repository.')
    parser.add_argument('packages', nargs='*')
    parser.add_argument('--all', action='store_true', help='check every package')
    parser.add_argument('--changed', nargs='?', const='origin/master', metavar='BASE', help='check the packages that differ from BASE (default: origin/master)')
    parser.add_argument('--links', action='store_true', help='also check that the links in the nuspec load')
    parser.add_argument('--pr-title', help='with --changed: also check that this title publishes the packages')
    parser.add_argument('--hook', action='store_true', help='read a Claude Code hook event from standard input')
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding='utf-8')
    sys.stderr.reconfigure(encoding='utf-8')
    if args.hook:
        return run_hook()

    root = find_root(Path(__file__).resolve().parent)
    packages = [folder_name(root, p) for p in args.packages]
    if args.all:
        packages += sorted(p.name for f in FOLDERS for p in (root / f).iterdir() if p.is_dir())
    if args.changed:
        if git(root, 'merge-base', args.changed, 'HEAD') is None:
            parser.error(f'can\'t compare with {args.changed}')
        packages += [p for p in changed_packages(root, args.changed) if p not in packages]
    if not packages:
        if args.changed:
            print('No package changed')
            return 0
        parser.error('name a package, or use --changed or --all')

    reports = {p: check(root, p, args.links, args.changed or 'origin/master') for p in packages}
    if args.changed and args.pr_title is not None:
        check_pull_request(root, args.changed, args.pr_title, [p for p in packages if package_folder(root, p)], reports)

    in_actions = os.environ.get('GITHUB_ACTIONS') == 'true'
    for report in reports.values():
        print(f'{report.package}: {"FAILED" if report.errors else "ok"}')
        for kind, items in (('error', report.errors), ('warning', report.warnings), ('not checked', report.unchecked)):
            for item in items:
                print(f'  {kind}: {item}')
                if in_actions and kind != 'not checked':
                    print(f'::{kind}::{report.package}: {item}')
    failed = [r.package for r in reports.values() if r.errors]
    print(f'{len(reports)} checked, {len(failed)} with errors')
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
