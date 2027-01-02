#!/usr/bin/env python3
"""Keeps one GitHub issue for each package in progress, with its status as a label.

  track_packages.py            show what would change
  track_packages.py --apply    change the issues

An issue is made for every open package pull request, and for packages in moderation that are new or need the
maintainer. Updates that only wait for a moderator get none, because the daily update run makes many of them.
The labels come from the pull requests and the Chocolatey gallery. An issue that someone closes isn't made again
for the same pull request. It needs Python 3.9 or later, git and gh.
"""
import argparse
import json
import re
import subprocess
import sys
import time
import urllib.error
from datetime import datetime
from pathlib import Path

SKILLS = Path(__file__).resolve().parents[2] / '.claude' / 'skills'
sys.path[:0] = [str(SKILLS / 'pending'), str(SKILLS / 'next-package')]
import pending  # noqa: E402
from candidates import WAIT  # noqa: E402

REPO = 'repos/mikecole/chocolatey-packages'
MAINTAINER = '/profiles/cole.mike'
LABELS = {   # The color and description of each. An issue has "package" and one of the others
    'package': ('ededed', 'A package in progress; kept up to date by the Track packages workflow'),
    'asked': ('fbca04', 'Waits until cole.mike is a maintainer of the package'),
    'granted': ('0e8a16', 'cole.mike is a maintainer now, so the pull request can be merged'),
    'pr-open': ('1d76db', 'Has an open pull request'),
    'in-moderation': ('c5def5', 'Waits for Chocolatey'),
    'needs-you': ('d93f0b', 'Needs the maintainer'),
}


def api(path, method='GET', **body):
    command = ['gh', 'api', f'{REPO}/{path}', '-X', method] + (['--input', '-'] if body else [])
    done = subprocess.run(command, input=json.dumps(body), capture_output=True, encoding='utf-8')
    if done.returncode:
        raise RuntimeError(f'{method} {path} failed: {done.stderr.strip()[:300]}')
    return json.loads(done.stdout) if done.stdout.strip() else None


def pages(path):
    found, number = [], 1
    while True:
        batch = api(f'{path}&per_page=100&page={number}')
        found += batch
        if len(batch) < 100:
            return found
        number += 1


def gallery_page(package_id):
    try:
        return pending.download(f'{pending.GALLERY}/packages/{package_id}')
    except urllib.error.HTTPError as problem:
        if problem.code != 404:
            raise
        return None


def of_open_pull(package_id, pull):
    if not WAIT.search(pull['body'] or ''):
        return 'pr-open', None
    if MAINTAINER in (gallery_page(package_id) or ''):
        return 'granted', f'cole.mike is a maintainer of this package now, so #{pull["number"]} can be merged.'
    return 'asked', None


def of_queued(package):
    """Failed checks that are answered already wait for a moderator, not for the maintainer."""
    answered = package['status'] in ('Responded', 'Updated')
    if answered or not pending.needs_look(package):
        return 'in-moderation', None
    reason = f'failed {" and ".join(package["failed"])}' if package['failed'] else f'has the status "{package["status"]}"'
    return 'needs-you', f'[{package["id"]} {package["version"]}]({package["url"]}) {reason}.'


def of_finished(package_id, pull):
    """For a package with no open pull request that isn't in moderation. 'done' and 'dropped' close the issue."""
    if pull and not pull['merged_at']:
        return 'dropped', f'#{pull["number"]} was closed without a merge.'
    page = gallery_page(package_id)
    rows = pending.version_rows(package_id, page) if page else []
    # The gallery gives only a date, and the push comes minutes after the merge
    merged = datetime.strptime(pull['merged_at'][:10], '%Y-%m-%d') if pull else datetime.min
    version, _, date, status = rows[0] if rows else ('', '', datetime.min, '')
    if rows and status not in pending.DONE and not pending.still_pending({'id': package_id, 'version': version}):
        return 'in-moderation', None   # Decided, but the page is an old copy: the next run sees the result
    if rows and date >= merged and status in pending.RELEASED:
        return 'done', f'{status}: {pending.GALLERY}/packages/{package_id}/{version}'
    if rows and date >= merged and status in pending.DONE:
        return 'needs-you', f'Version {version} has the status "{status}" on the gallery.'
    if pull and (datetime.now() - merged).days < 2:
        return 'in-moderation', None   # Just merged: the push may still be running
    return 'needs-you', 'The gallery shows no version in moderation and no new approved one. Was it pushed or rejected?'


def main():
    parser = argparse.ArgumentParser(description='Keeps an issue for each package in progress.')
    parser.add_argument('--apply', action='store_true', help='change the issues, instead of only showing the changes')
    apply = parser.parse_args().apply

    queue = {p['id'].lower(): p for p in pending.find_packages()}
    pulls = {}
    for pull in pages('pulls?state=open'):
        name = re.search(r'\bAdd (\S+) package$', pull['title'])
        if name and (pull['head']['repo'] or {}).get('full_name') == REPO[6:]:   # Not from a fork
            pulls[name[1].lower()] = pull
    issues, closed_pulls = {}, set()
    for issue in pages('issues?state=all&labels=package'):
        number = re.search(r'^Pull request: #(\d+)', issue['body'] or '', re.M)
        issue['pull'] = int(number[1]) if number else None
        if issue['state'] == 'open':
            issues[issue['title'].lower()] = issue
        else:
            closed_pulls.add(issue['pull'])

    if apply:
        existing = {label['name'] for label in pages('labels?')}
        for name, (color, description) in LABELS.items():
            if name not in existing:
                api('labels', 'POST', name=name, color=color, description=description)

    wanted = {i for i, pull in pulls.items() if pull['number'] not in closed_pulls}
    wanted |= {i for i, p in queue.items() if p['kind'] == 'new' or of_queued(p)[0] == 'needs-you'}
    problems = 0
    for package_id in sorted(wanted | set(issues)):
        issue, pull = issues.get(package_id), pulls.get(package_id)
        try:
            if pull:
                status, note = of_open_pull(package_id, pull)
            elif package_id in queue:
                status, note = of_queued(queue[package_id])
            else:
                status, note = of_finished(package_id, api(f'pulls/{issue["pull"]}') if issue['pull'] else None)
            old = next((n['name'] for n in issue['labels'] if n['name'] in LABELS and n['name'] != 'package'), None) if issue else None
            if status == old:
                continue
            print(f'{package_id}: {old or "new"} -> {status}' + (f' ({note})' if note else ''))
            if not apply:
                continue
            if not issue:
                body = f'Gallery: {pending.GALLERY}/packages/{package_id}\n'
                if pull:
                    body = f'Pull request: #{pull["number"]}\n' + body
                issue = api('issues', 'POST', title=package_id, body=body, labels=['package', status])
            elif status not in ('done', 'dropped'):
                others = [n['name'] for n in issue['labels'] if n['name'] != old]
                api(f'issues/{issue["number"]}', 'PATCH', labels=others + [status])
            if note:
                api(f'issues/{issue["number"]}/comments', 'POST', body=note)
            if status in ('done', 'dropped'):
                api(f'issues/{issue["number"]}', 'PATCH', state='closed',
                    state_reason='completed' if status == 'done' else 'not_planned')
            time.sleep(1)   # GitHub limits how fast issues and comments can be made
        except (OSError, ValueError, RuntimeError) as problem:
            problems += 1
            print(f'::error::{package_id}: {problem}')
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
