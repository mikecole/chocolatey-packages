## Automatic Folder

Packages here are updated automatically by [Chocolatey-AU](https://github.com/chocolatey-community/chocolatey-au). Each package has an `update.ps1` that finds the latest version and download URL.

Execute `update_all.ps1` in the repository root to run the updater with default options. The **Update packages** workflow runs it daily, on every push to `master` and on demand (see `.github/workflows/update.yml`).

To set up a local run, follow [setup/README.md](../setup/README.md).

To list the packages that implement an AU updater, run `Get-AUPackages` or `lsau` in this directory.

**NOTE:** Packages for AU are normal packages. Don't use `--auto` when creating them, because AU doesn't need replacement tokens.
