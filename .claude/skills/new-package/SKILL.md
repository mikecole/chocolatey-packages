---
name: new-package
description: The steps for making a new Chocolatey package in this repository, from the duplicate check to the tested pull request and the question to merge it. Use whenever a new package is to be built or a package is taken over from another maintainer, also for each package of a batch.
user-invocable: false
---

# New package

One package has one branch (`claude/<id>-package`, unless the session has to use another) and one pull request. In a
batch, open each pull request as soon as that package is ready, so that a slow one doesn't hold up the rest.

The README explains the layout, the updater and the workflows. This is the order to work in, and what is easy to miss.

## 1. Before any files

- **Id:** for a package request, use the name from the request.
- **Duplicates:** `python3 .claude/skills/next-package/candidates.py "<id>=<full name>"`. If the software is on Chocolatey
  under another id, stop and tell the user.
- **Terms and download:** check the license, and get the newest version from the publisher, not from winget or Scoop.
- **Similar package:** find one in `automatic/` with the same kind of download (MSI, Inno Setup, NSIS, zip, single exe),
  preferably a recent one, and follow its style.

If the package can't be completed, stop there and work out with the user what to do. Don't quietly skip it.

## 2. Icon

Put it in `icons/<id>.png`, commit it on its own, and push that commit before anything opens the link: jsDelivr remembers a
404 for a while, and then the test fails too. The nuspec links to that commit:
`https://cdn.jsdelivr.net/gh/mikecole/chocolatey-packages@<full commit SHA>/icons/<id>.png`. Without an icon from the
project, leave `iconUrl` out.

## 3. Files

`automatic/<id>/` holds `<id>.nuspec`, `tools/` and `update.ps1`. A hook runs `check_package.py` after each edit, so fix what
it reports. It can't see these:

- **Description:** plain words, first what the program does. Under "Notes", say what surprises people: where settings
  are, that it updates itself, that virus scanners flag it, what an uninstall leaves.
- **Architecture:** refuse to install where there is no build for it, with a clear message.
- **Running program:** close it before an upgrade or uninstall, but only processes from the package's own folder.
- **Self-updating program:** leave a newer installed version alone.
- **Uninstall:** remove everything but the user's own files. electron-builder uninstallers leave file types and
  `%LOCALAPPDATA%\<name>-updater`.
- **Console and windowed programs:** a windowed exe in the package folder needs a `.gui` file, one that shouldn't get a
  command needs `.ignore`.
- **Updater:** use the checksum that GitHub publishes for the file if there is one. If the install script saves the download
  in `tools`, use `-ChecksumFor none` with `Get-RemoteChecksum`. If the server sends the file with
  `Content-Encoding: gzip`, copy the way `automatic/vonage/update.ps1` does it. `au_GetLatest` must throw on an unexpected
  tag or a missing file, not guess.

Then run `python3 .github/scripts/check_package.py --links <id>`.

## 4. Commit and test

Commit with the message `[PUSH <id>] Add <id> package`. The tag belongs in the commit and in the pull request's title: a
squash merge of a single commit uses the commit's message, and without the tag the merge publishes nothing.

Push the branch, then start both runs on it:

```bash
gh api -X POST repos/mikecole/chocolatey-packages/actions/workflows/test-package.yml/dispatches -f ref=<branch> -f "inputs[package]=<id>"
```

```bash
gh api -X POST repos/mikecole/chocolatey-packages/actions/workflows/update.yml/dispatches -f ref=<branch> -f "inputs[only_packages]=<id>" -f "inputs[forced_packages]=<id>"
```

The second is a dry run of the updater. **Never start it with `ref=master` for this:** there it pushes to Chocolatey.

Find the runs with `gh api 'repos/mikecole/chocolatey-packages/actions/runs?branch=<branch>&event=workflow_dispatch'`, and
check that their `head_sha` is your commit. Read the whole log, not only the result: warnings about left-over files, "no
window", and an upgrade that "wasn't tested" don't fail the run. Pass `inputs[launch]` if the wrong program was started.

After a change to the package, test again. The results have to be from the files that get merged.

## 5. Screenshot

```bash
python3 .claude/skills/new-package/screenshots.py <run id> <folder outside the repository>
```

Look at the image. An error message or an empty desktop means that the package isn't ready, even if the run passed. Crop it
to the app's window, commit it as `screenshots/<id>.png`, and push:

```bash
python3 .claude/skills/new-package/screenshots.py --crop X,Y,WIDTH,HEIGHT <folder>/launched.jpg screenshots/<id>.png
```

## 6. Pull request

Title: `[PUSH <id>] Add <id> package`. If merging has to wait, such as until the user is a maintainer, put "Wait with
merging" and the reason at the top of the description. `candidates.py` looks for those words.

Description, in this order, short and in plain words:

1. What it adds: id, version, what the program is, kind of download, license. Then decisions that the user should know.
2. `## Tested`: what was tested, with links to the runs. Say what the tests showed, not that everything works.
3. `## Not tested`: what wasn't, such as real use, a Windows 10 or 11 desktop, and the updater's real push.
4. `## Screenshot (<version>)`: the image, linked by commit:
   `https://raw.githubusercontent.com/mikecole/chocolatey-packages/<commit SHA>/screenshots/<id>.png`

Wait for the "Check package files" check on it.

## 7. Ask to merge

Run `python3 .claude/skills/pending/pending.py --count`. Then send the user the screenshot and the pull request's link, say
how many are pending, and ask whether to merge this one. Merge only after a yes for this pull request, as a squash with the
title kept.

After the merge, check that the "Update packages" run on `master` pushed the package, and that its gallery page exists.
Only then say that it is published for moderation. If it came from the backlog Sheet, offer to set its Status to
"In moderation".

Don't comment on a package request at this point. That happens after the approval, and only after asking the user.
