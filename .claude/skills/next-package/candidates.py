#!/usr/bin/env python3
"""Checks whether possible new packages are still free to make.

  candidates.py duckduckgo "arc=Arc browser"    check these; the name after = is searched for on the gallery
  candidates.py --open-prs                      list the open package pull requests

For each package it says whether it is in this repository, in an open pull request or on a leftover branch, or
has a page on the Chocolatey gallery (also one with only rejected or unlisted versions), and which packages
the gallery finds for its name. A free id doesn't mean that the software is new: read the search results.
It needs Python 3.9 or later, git, and gh for the pull requests. If a check can't be made, it says so.
"""
import argparse
import json
import re
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

GALLERY = 'https://community.chocolatey.org'
REPO = 'mikecole/chocolatey-packages'
WAIT = re.compile(r'wait with merging|(don\W?t|do not) merge|merge (this )?only', re.I)
ATOM = '{http://www.w3.org/2005/Atom}'
DATA = '{http://schemas.microsoft.com/ado/2007/08/dataservices}'


def run(*command):
    result = subprocess.run(command, capture_output=True, text=True, encoding='utf-8', cwd=Path(__file__).parent)
    if result.returncode:
        raise RuntimeError(f'{" ".join(command[:3])} failed: {result.stderr.strip()[:200]}')
    return result.stdout


def fetch(url):
    """(status, body); waits and tries again if the gallery says there were too many requests"""
    for attempt in range(4):
        try:
            request = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
            with urllib.request.urlopen(request, timeout=60) as response:
                return response.status, response.read()
        except urllib.error.HTTPError as problem:
            if problem.code == 404:
                return 404, b''
            if problem.code not in (429, 502, 503, 504) or attempt == 3:
                raise
            time.sleep(20 * (attempt + 1))


def open_prs():
    prs = {}
    for page in range(1, 20):
        batch = json.loads(run('gh', 'api', f'repos/{REPO}/pulls?state=open&per_page=100&page={page}'))
        for pr in batch:
            match = re.search(r'\[PUSH ([^\]\s]+)', pr['title']) or re.search(r'^Add (\S+) package', pr['title'])
            if match:
                prs[match[1].lower()] = {'number': pr['number'], 'waits': bool(WAIT.search(pr['body'] or ''))}
        if len(batch) < 100:
            return prs
    return prs


def repository():
    run('git', 'fetch', '-q', 'origin', 'master')
    # --full-tree: without it, git looks in the folder this runs from
    names = [n for folder in ('automatic', 'manual')
             for n in run('git', 'ls-tree', '--full-tree', '-d', '--name-only', f'FETCH_HEAD:{folder}').split('\n') if n]
    if not names:
        raise RuntimeError('found no package folders')
    branches = re.findall(r'refs/heads/claude/(\S+)-package$', run('git', 'ls-remote', '--heads', 'origin'), re.M)
    return {n.lower() for n in names}, {b.lower() for b in branches}


def search(term):
    query = urllib.parse.urlencode({'searchTerm': f"'{term.replace(chr(39), chr(39) * 2)}'", 'targetFramework': "''",
                                    'includePrerelease': 'true', '$filter': 'IsLatestVersion', '$top': '8'})
    _, body = fetch(f'{GALLERY}/api/v2/Search()?{query}')
    found = []
    for entry in ET.fromstring(body).iter(f'{ATOM}entry'):
        value = lambda tag: next((e.text or '' for e in entry.iter(DATA + tag)), '')
        found.append(f'{entry.findtext(ATOM + "title")} ({value("Title")}, {value("Version")})')
    return found


def main():
    parser = argparse.ArgumentParser(description='Checks whether possible new packages are still free to make.')
    parser.add_argument('candidates', nargs='*', metavar='id[=name]')
    parser.add_argument('--open-prs', action='store_true', help='list the open package pull requests')
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding='utf-8')
    if not args.candidates and not args.open_prs:
        parser.error('name a package, or use --open-prs')

    unchecked = []
    prs, folders, branches = {}, set(), set()
    try:
        prs = open_prs()
    except (RuntimeError, ValueError) as problem:
        unchecked.append(f'open pull requests ({problem})')
    if args.candidates:
        try:
            folders, branches = repository()
        except RuntimeError as problem:
            unchecked.append(f'folders and branches of the repository ({problem})')

    if args.open_prs:
        ready = {k: v for k, v in prs.items() if not v['waits']}
        print(f'{len(prs)} open package pull requests; {len(prs) - len(ready)} say to wait with merging')
        for name, pr in sorted(ready.items()):
            print(f'  doesn\'t say to wait: {name} https://github.com/{REPO}/pull/{pr["number"]}')

    for candidate in args.candidates:
        package, _, name = candidate.partition('=')
        key = package.lower()
        taken, notes = [], []
        if key in folders:
            taken.append('already in this repository')
        if key in prs:
            taken.append(f'open pull request {prs[key]["number"]}')
        elif key in branches and key not in folders:
            notes.append(f'there is a branch claude/{key}-package without an open pull request; find out why')
        if not taken:
            try:
                status, _ = fetch(f'{GALLERY}/packages/{urllib.parse.quote(package)}')
                if status != 404:
                    taken.append(f'has a gallery page: {GALLERY}/packages/{package}')
                found = list(dict.fromkeys(hit for term in dict.fromkeys((name or package, package)) for hit in search(term)))
                notes.append('gallery search: ' + ('; '.join(found) if found else 'nothing'))
            except (OSError, ET.ParseError) as problem:
                unchecked.append(f'the gallery for {package} ({problem})')
                notes.append('NOT CHECKED on the gallery')
        print(f'{package}: {"TAKEN, " + ", ".join(taken) if taken else "id is free" if "NOT CHECKED on the gallery" not in notes else "unknown"}')
        for note in notes:
            print(f'  {note}')
    for item in unchecked:
        print(f'NOT CHECKED: {item}')
    return 1 if unchecked else 0


if __name__ == '__main__':
    sys.exit(main())
