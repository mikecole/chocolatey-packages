#!/usr/bin/env python3
"""Lists the packages waiting for Chocolatey's moderation, from the maintainer's public profile page.

The profile leaves out versions that are still in the automated checks. So this also opens the gallery page of every
package whose version changed on origin/master in the last days, and adds the versions that are still pending there.

  pending.py            a summary by status, and every package
  pending.py --count    one line: the number pending and the free slots
  pending.py --json     the same data for other scripts

It needs only Python 3.9 or later and git, and no login. A package counts as an update if it is also in the
profile's list of published packages, or has an approved version on its own page. If a page changes so that it can't be
read, or git can't fetch, this fails instead of reporting a wrong number.
"""
import argparse
import html
import json
import re
import subprocess
import sys
import urllib.error
import urllib.request
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
from pathlib import Path, PurePosixPath

GALLERY = 'https://community.chocolatey.org'
PROFILE = f'{GALLERY}/profiles/cole.mike'
RECENT_DAYS = 3   # How far back to look for pushed versions that the profile may leave out
LIMIT = 25   # A soft limit on packages in moderation at once
CHECKS = ('validation', 'verification', 'scan')   # The three badges on each package, in order
# What each status means, in the order they are shown
STATUSES = {
    'Waiting': 'waits for the maintainer',
    'Responded': 'the maintainer answered, waits for a moderator',
    'Updated': 'a new upload after a review, waits for a moderator',
    'Ready': 'passed the automated checks, waits for a moderator',
    'Pending Automated Review': 'automated checks are still running',
}
RELEASED = {'Approved', 'Exempted'}
DONE = RELEASED | {'Rejected', 'Unknown'}   # No longer in moderation


def text(fragment):
    return ' '.join(html.unescape(re.sub(r'<[^>]+>', ' ', fragment)).split())


def parse(page):
    total = re.search(r'<h4[^>]*>\s*([\d,]+)\s*</h4>\s*<a id="profileModerationLink"', page)
    if not total:
        raise ValueError('the profile page has no "Packages in Queue" number')
    total = int(total[1].replace(',', ''))
    start = page.find('id="profileModerationSection"')
    end = page.find('<h3', start)
    if start < 0 and total:
        raise ValueError('the profile page has no list of packages in moderation')
    queue, rest = (page[start:end], page[end:]) if start >= 0 else ('', page)
    published = {m.lower() for m in re.findall(r'href="/packages/([^/"]+)', rest)}

    packages = []
    for card in re.split(r'<div class="card h-100', queue)[1:]:
        link = re.search(r'href="/packages/([^/"]+)/([^/"]+)"[^>]*>(.*?)</a>', card, re.S)
        fields = {text(k).rstrip(':'): text(v) for k, v in re.findall(r'<strong>(.*?)</strong>(.*?)</li>', card, re.S)}
        if not link or 'Package Status' not in fields:
            raise ValueError('a package in the queue has no link or status')
        badges = re.findall(r'class="status-([\w-]+)"', card)
        packages.append({
            'id': link[1], 'version': link[2], 'title': text(link[3]),
            'status': fields['Package Status'], 'submitted': fields.get('Submitted Date', ''),
            'kind': 'update' if link[1].lower() in published else 'new',
            'failed': [name for name, badge in zip(CHECKS, badges) if 'fail' in badge],
            'url': f'{GALLERY}/packages/{link[1]}/{link[2]}',
        })
    if len(packages) != total:
        raise ValueError(f'the profile page says {total} are in the queue, but lists {len(packages)}')
    return packages


def download(url):
    request = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read().decode('utf-8')


def git(*args):
    done = subprocess.run(['git', *args], cwd=Path(__file__).parent, capture_output=True, encoding='utf-8')
    if done.returncode:
        raise ValueError(f'git {args[0]} failed: {done.stderr.strip()}')
    return done.stdout.strip()


def recently_changed():
    """The ids of the packages whose version changed on origin/master in the last RECENT_DAYS days."""
    since = datetime.now(timezone.utc) - timedelta(days=RECENT_DAYS)
    git('fetch', '--quiet', 'origin', '+refs/heads/master:refs/remotes/origin/master')
    # A shallow clone may not go back far enough. Its oldest commits seem to add every file, so skip those without a parent
    for _ in range(10):
        if git('rev-parse', '--is-shallow-repository') != 'true':
            break
        oldest = git('log', '--max-parents=0', '--format=%ct', 'origin/master').split()
        if max(map(int, oldest)) < since.timestamp():
            break
        git('fetch', '--quiet', '--deepen=100', 'origin', 'master')
    else:
        raise ValueError(f'the git history doesn\'t go back {RECENT_DAYS} days')
    files = git('log', 'origin/master', '--min-parents=1', f'--since={since.isoformat()}', '-G<version>',
                '--name-only', '--format=', '--', ':(top)*.nuspec').splitlines()
    return sorted({PurePosixPath(f).stem for f in files if f})


def version_rows(package_id, page):
    """(version, title, date, status) of every version in the Version History of a package's page, newest first."""
    start = page.rfind('Version History')
    table = page[start:page.find('</table>', start)] if start >= 0 else ''
    if '>Status</th>' not in table:
        raise ValueError(f'the page of {package_id} has no version history')
    rows = []   # Stays empty for a package with every version unlisted
    for row in re.split(r'<tr\b', table)[1:]:
        cells = re.findall(r'<td\b[^>]*>(.*?)</td>', row, re.S)
        if not cells:
            continue   # The heading
        version = re.search(r'<span>([^<]+)</span>', cells[1]) if len(cells) == 5 else None
        if not version:
            raise ValueError(f'a row in the version history of {package_id} can\'t be read')
        title = text(cells[1][:version.start()])
        date = datetime.strptime(text(cells[3]), '%A, %B %d, %Y')
        rows.append((version[1].strip(), title, date, text(cells[4])))
    return rows


def parse_versions(package_id, page):
    """Every version of a package that is still in moderation."""
    rows = version_rows(package_id, page)
    kind = 'update' if any(status in RELEASED for *_, status in rows) else 'new'
    return [{
        'id': package_id, 'version': version, 'title': title, 'status': status,
        'submitted': date.strftime('%d %b %Y'),
        'kind': kind, 'failed': [], 'url': f'{GALLERY}/packages/{package_id}/{version}',
    } for version, title, date, status in rows if status not in DONE]


def pending_versions(package_id):
    try:
        page = download(f'{GALLERY}/packages/{package_id}')
    except urllib.error.HTTPError as problem:
        if problem.code != 404:
            raise
        print(f'Not counted: {package_id} has no page on the gallery (not pushed yet, or rejected)', file=sys.stderr)
        return []
    return parse_versions(package_id, page)


def still_pending(package):
    """Asks the gallery's API, because its pages can be cached copies from before an approval."""
    try:
        entry = download(f"{GALLERY}/api/v2/Packages(Id='{package['id']}',Version='{package['version']}')")
    except urllib.error.HTTPError as problem:
        if problem.code != 404:
            raise
        return True   # Not in the API, so the page is all there is
    status = re.search(r'<d:PackageStatus>([^<]*)', entry)
    return not (status and status[1] in DONE)


def find_packages():
    with ThreadPoolExecutor(8) as pool:
        recent = pool.map(pending_versions, recently_changed())
        packages = [package for versions in recent for package in versions]
    # Read the profile last, so that a version whose checks end meanwhile is on it
    queue = parse(download(PROFILE))
    listed = {(p['id'].lower(), p['version'].lower()) for p in queue}
    hidden = [p for p in packages if (p['id'].lower(), p['version'].lower()) not in listed]
    return queue + [p for p in hidden if still_pending(p)]


def needs_look(package):
    return bool(package['failed']) or package['status'] not in STATUSES or package['status'] == 'Waiting'


def main():
    parser = argparse.ArgumentParser(description='Lists the packages waiting for Chocolatey\'s moderation.')
    parser.add_argument('--count', action='store_true', help='print only the number')
    parser.add_argument('--json', action='store_true', help='print JSON')
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding='utf-8')
    try:
        packages = find_packages()
    except (OSError, ValueError) as problem:
        print(f'Can\'t tell how many are pending: {problem}', file=sys.stderr)
        return 1

    free = LIMIT - len(packages)
    if args.json:
        print(json.dumps({'pending': len(packages), 'limit': LIMIT, 'free': free, 'packages': packages}, indent=1, ensure_ascii=False))
        return 0
    kinds = Counter(p['kind'] for p in packages)
    slots = f'{free} free' if free >= 0 else f'{-free} over'
    print(f'{len(packages)} pending of {LIMIT} ({slots}): {kinds["new"]} new, {kinds["update"]} updates')
    if args.count:
        return 0

    look = [p for p in packages if needs_look(p)]
    print('\nNeeds a look:' if look else '\nNothing needs a look')
    for p in look:
        reason = f'failed {", ".join(p["failed"])}' if p['failed'] else p['status']
        print(f'  {p["id"]} {p["version"]}: {reason}  {p["url"]}')
    order = list(STATUSES)
    counts = Counter(p['status'] for p in packages)
    for status in sorted(counts, key=lambda s: order.index(s) if s in order else -1):
        print(f'\n{status}: {counts[status]}' + (f' ({STATUSES[status]})' if status in STATUSES else ''))
        for p in packages:
            if p['status'] == status:
                print(f'  {p["id"]} {p["version"]}, {p["kind"]}, submitted {p["submitted"]}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
