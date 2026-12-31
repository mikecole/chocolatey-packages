#!/usr/bin/env python3
"""Lists the packages waiting for Chocolatey's moderation, from the maintainer's public profile page.

  pending.py            a summary by status, and every package
  pending.py --count    one line: the number pending and the free slots
  pending.py --json     the same data for other scripts

It needs only Python 3.9 or later, and no login. A package counts as an update if it is also in the
profile's list of published packages. If the page changes so that it can't be read, this fails instead of
reporting a wrong number.
"""
import argparse
import html
import json
import re
import sys
import urllib.request
from collections import Counter

PROFILE = 'https://community.chocolatey.org/profiles/cole.mike'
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
            'url': f'https://community.chocolatey.org/packages/{link[1]}/{link[2]}',
        })
    if len(packages) != total:
        raise ValueError(f'the profile page says {total} are in the queue, but lists {len(packages)}')
    return packages


def needs_look(package):
    return bool(package['failed']) or package['status'] not in STATUSES or package['status'] == 'Waiting'


def main():
    parser = argparse.ArgumentParser(description='Lists the packages waiting for Chocolatey\'s moderation.')
    parser.add_argument('--count', action='store_true', help='print only the number')
    parser.add_argument('--json', action='store_true', help='print JSON')
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding='utf-8')
    try:
        request = urllib.request.Request(PROFILE, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(request, timeout=60) as response:
            packages = parse(response.read().decode('utf-8'))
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
