$ErrorActionPreference = 'Stop'

# Cap installs per user. Match the publisher's own key, as "Cap" is too short a name to search for.
$key = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Cap' -ErrorAction SilentlyContinue
$uninstaller = if ($key.UninstallString) { $key.UninstallString.Trim('"') }
if (-not $uninstaller -or -not (Test-Path $uninstaller)) {
  Write-Warning 'Cap is already uninstalled, or was installed by another user'
  return
}
$installDir = Split-Path -Parent $uninstaller

# _?= makes the NSIS uninstaller run in place, so this waits for it to finish. It must come last,
# unquoted. The uninstaller then can't delete itself, so remove it and the emptied folder here.
Uninstall-ChocolateyPackage -PackageName 'cap' -FileType 'exe' -SilentArgs "/S _?=$installDir" `
  -ValidExitCodes @(0) -File $uninstaller
Remove-Item $uninstaller -Force -ErrorAction SilentlyContinue
if ((Test-Path $installDir) -and -not (Get-ChildItem $installDir -Recurse -Force -File)) { Remove-Item $installDir -Recurse -Force }
