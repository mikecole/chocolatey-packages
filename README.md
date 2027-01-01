# Chocolatey Packages

[![Update packages](https://img.shields.io/github/actions/workflow/status/mikecole/chocolatey-packages/update.yml?branch=master&style=flat-square&logo=github&label=Update%20packages)](https://github.com/mikecole/chocolatey-packages/actions/workflows/update.yml)
[![Update report](https://img.shields.io/badge/Report-blue?style=flat-square&label=Update)](https://gist.github.com/mikecole/fc383d2a7d15fa7825ca98990d04357a)
[![Chocolatey: cole.mike](https://img.shields.io/badge/cole.mike-yellowgreen?style=flat-square&logo=chocolatey&label=Chocolatey)](https://community.chocolatey.org/profiles/cole.mike)

Source for packages I maintain on the [Chocolatey Community Repository](https://community.chocolatey.org/profiles/cole.mike).

If you have a problem with one of these packages, please [open an issue](https://github.com/mikecole/chocolatey-packages/issues) here instead of using **Contact Maintainers** on the Chocolatey site.

## Layout

| Folder | Contents |
|---|---|
| `automatic/` | Packages updated automatically by [Chocolatey-AU](https://github.com/chocolatey-community/chocolatey-au). Each one has an `update.ps1`. |
| `manual/` | Packages updated by hand |
| `icons/` | Package icons. They're kept here, not in the packages, so older gallery versions that link to them keep working. |
| `screenshots/` | Each package's app after its last test install, cropped from the **Test package** workflow. Used in pull requests. Not every package has one. |
| `setup/` | `au_setup.ps1`, for running AU on your own machine |
| `.github/` | The GitHub Actions workflows and their scripts |
| `.claude/` | Settings for Claude Code: a hook that checks packages while they're edited, and skills: `/pending` (packages in moderation), `/next-package [quantity]` (what to package next) and `new-package`, which Claude follows by itself |

## Automatic packages

Each folder in [`automatic/`](automatic) is one package.

### How updates work

The **Update packages** workflow (`.github/workflows/update.yml`) runs `update_all.ps1` daily, on every push to `master`, and on demand (Actions → Update packages → Run workflow, where you can also force packages). For each package, AU:

1. Runs the package's `au_GetLatest` to find the latest version and download URL.
2. If the version is newer than the nuspec, updates the URLs and checksums, packs it and pushes it to the community repository.
3. Commits the change back to `master` with an `AU: … [skip ci]` message.

Each run publishes a report and the update history to the [update report gist](https://gist.github.com/mikecole/fc383d2a7d15fa7825ca98990d04357a), and uploads them with AU's working files as the `au-output` artifact. A run fails if any package has an error, and GitHub emails you about the failed run. Updates of a package whose first version is still in moderation aren't pushed, because Chocolatey refuses them. The report lists those packages as ignored, and a later run pushes the newest version.

The workflow uses these repository settings (Settings → Secrets and variables → Actions):

| Name | Kind | What it's for |
|---|---|---|
| `CHOCO_API_KEY` | secret | Chocolatey community repository API key, for pushing packages |
| `GIST_TOKEN` | secret | GitHub personal access token with the `gist` scope, for the update report gist |
| `AU_PUSH` | variable | `true` to push packages, commit updates and update the gist. Unset or anything else is a dry run that only reports; runs on other branches are always dry runs. |

Some packages, such as `caffeine` and `line`, have a download URL without a version. When the publisher replaces the file, the package's checksum no longer matches and installs fail. The **Check unversioned downloads** workflow (`.github/workflows/check-downloads.yml`) finds these packages by itself, compares their files with the packages' checksums every hour, and starts **Update packages** for just the ones that changed. New packages need no setup. To see which packages it checks, run `pwsh .github/scripts/Check-Downloads.ps1 -List`.

If the file changed but its version didn't, the update adds the date as a fourth version part, for example `1.98.0.20261224`. That isn't possible for packages whose versions already have four parts, such as `line` and `peace`: their update run then fails, and the package needs a fix by hand.

New versions then go through [moderation](https://docs.chocolatey.org/en-us/community-repository/moderation/) on the community repository before they're public.

### Commit message commands

On a push to `master` (not a scheduled run), these in the commit message change what the update run does:

| Command | Effect |
|---|---|
| `[AU pkg1 pkg2:ver]` | Force an update of the listed packages, optionally to a specific version |
| `[PUSH pkg1 pkg2]` | Pack and push the listed packages as they are, without running AU |
| `[skip ci]` | Don't run |

### Running AU locally

On Windows with PowerShell 5.1 or later:

```powershell
.\setup\au_setup.ps1          # installs Chocolatey-AU
.\update_all.ps1              # check all automatic packages
cd automatic\zoom; .\update.ps1   # or just one package
```

To avoid pushing anything, leave `$Env:au_Push` unset (`update_all.ps1` only pushes when it's `true`).

## Checking a package's files

`.github/scripts/check_package.py` finds mistakes in the nuspec and scripts without installing anything. It needs only Python 3.9 or later:

```
python3 .github/scripts/check_package.py kimi            # one or more packages
python3 .github/scripts/check_package.py --changed       # the packages that differ from origin/master
python3 .github/scripts/check_package.py --links kimi    # also check that the nuspec's links load
```

What Chocolatey requires, or would break the package, is always an error. What it only recommends is an error in a new package and a warning in one that's on `master` already. Links that a server or the network refuses are listed as not checked.

It runs in three places:

- while Claude Code works on a package, through the hook in `.claude/settings.json`
- on every pull request that changes a package (**Check package files** workflow), where it also checks that the title of a new package's pull request has `[PUSH <id>]`
- at the start of the **Test package** workflow

## Testing a package

The **Test package** workflow (Actions → Test package → Run workflow) installs a package from this repo on a fresh GitHub-hosted Windows machine, roughly the way the community repository's [package verifier](https://docs.chocolatey.org/en-us/community-repository/moderation/package-verifier) does:

- removes the Chocolatey extensions that come with the runner, because the verifier doesn't have them
- packs the package and installs that exact version, with dependencies from the community repository
- fails if an install or the uninstall doesn't finish within the timeout, which usually means an installer is waiting on a dialog, and saves a screenshot
- reports any app window that opens after the install
- launches the app and takes a screenshot, and warns if the app shows no window, unless it's a console app
- installs it again over the existing install, as an upgrade would run the installer
- upgrades to a copy of the package with a lower version number, and reports whether that installed the app again or left it alone. An app that updates itself should be left alone.
- after the uninstall, installs the previous version of the app, upgrades it with the package, and uninstalls it. The previous version comes from the community repository, or for a new package from the previous release on GitHub. It says so when there is none; then it upgrades to a copy with a higher version number instead. Turn the upgrades off with `upgrade_test` for very large downloads.
- fails if the uninstall leaves an uninstall entry, a shortcut, a startup entry, the package folder or program files behind, and warns about other left-over folders, file types and other registrations, services and scheduled tasks. Windows adds some of those itself, so read the warnings.
- uploads screenshots and `chocolatey.log` as an artifact

GitHub's runners are Windows Server 2022/2025. The verifier uses Windows Server 2019 ([chocolatey-test-environment-box](https://github.com/chocolatey-community/chocolatey-test-environment-box)), so a pass here is strong evidence but not a guarantee.

## Adding an automatic package

1. Create `automatic/<id>/` with `<id>.nuspec` and `tools/chocolateyInstall.ps1`.
2. Add an `update.ps1` that imports `Chocolatey-AU` and defines `au_GetLatest` and `au_SearchReplace` (see the existing packages and [AU's instructions](https://github.com/chocolatey-community/chocolatey-au#creating-the-package-updater-script)).
3. Put the icon in `icons/` and reference it from the nuspec by a commit-pinned URL.
4. Run `check_package.py` on it, and the **Test package** workflow before merging.

## License

[Apache License 2.0](LICENSE.md)
