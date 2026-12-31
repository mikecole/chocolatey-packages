#!/usr/bin/env python3
"""Saves the screenshots of a "Test package" run, which the job log holds as base64 JPEGs.

  screenshots.py <run id> <folder>                                 save all of them as <folder>/<name>.jpg
  screenshots.py --crop X,Y,WIDTH,HEIGHT <image> <file.png>        crop one to the app's window

Look at a screenshot before you crop it. It needs gh, and Pillow for --crop.
"""
import argparse
import base64
import re
import subprocess
import sys
from pathlib import Path

REPO = 'mikecole/chocolatey-packages'


def gh(path, *options):
    return subprocess.run(['gh', 'api', path, *options], capture_output=True, check=True).stdout.decode('utf-8', 'replace')


def save(run, folder):
    jobs = gh(f'repos/{REPO}/actions/runs/{run}/jobs', '--jq', '.jobs[].id').split()
    folder.mkdir(parents=True, exist_ok=True)
    name, data, saved = None, [], 0
    for job in jobs:
        for line in gh(f'repos/{REPO}/actions/jobs/{job}/logs').splitlines():
            line = re.sub(r'^\ufeff?\S+Z ', '', line).strip()   # The log's timestamp
            if line.startswith('BEGIN SCREENSHOT '):
                name, data = line[17:], []
            elif line.startswith('END SCREENSHOT ') and name:
                path = folder / (Path(name.replace('\\', '/')).stem + '.jpg')
                path.write_bytes(base64.b64decode(''.join(data), validate=True))
                print(path)
                name, saved = None, saved + 1
            elif name:
                data.append(line)
    if not saved:
        print('The log has no screenshots. Has the run finished?', file=sys.stderr)
    return 0 if saved else 1


def crop(area, source, target):
    from PIL import Image
    x, y, width, height = (int(n) for n in area.split(','))
    with Image.open(source) as image:
        if x < 0 or y < 0 or width < 1 or height < 1 or x + width > image.width or y + height > image.height:
            print(f'That is outside the image, which is {image.width} x {image.height}', file=sys.stderr)
            return 1
        image.crop((x, y, x + width, y + height)).save(target, 'PNG', optimize=True)
    print(f'{target}: {width} x {height}')
    return 0


def main():
    parser = argparse.ArgumentParser(description='Saves the screenshots of a "Test package" run.')
    parser.add_argument('source', help='run id, or with --crop the image')
    parser.add_argument('target', type=Path, help='folder, or with --crop the PNG file to write')
    parser.add_argument('--crop', metavar='X,Y,WIDTH,HEIGHT')
    args = parser.parse_args()
    return crop(args.crop, args.source, args.target) if args.crop else save(args.source, args.target)


if __name__ == '__main__':
    sys.exit(main())
