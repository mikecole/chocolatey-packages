$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$installDir = Get-Content (Join-Path $toolsDir 'install-dir.txt') -Encoding UTF8 | Select-Object -First 1
$uninstaller = if ($installDir) { Join-Path $installDir 'Uninstall.exe' }
if (-not $uninstaller -or -not (Test-Path $uninstaller)) {
  Write-Warning 'Rocq Platform is already uninstalled'
  return
}

# _?= makes the NSIS uninstaller run in place, so this waits for it to finish. It must come last,
# unquoted. The uninstaller then can't delete itself, so remove it and the emptied folder here.
Uninstall-ChocolateyPackage -PackageName 'rocq-platform' -FileType 'exe' -SilentArgs "/S _?=$installDir" `
  -ValidExitCodes @(0) -File $uninstaller
# It also leaves its own coq-shell.ico behind.
Remove-Item $uninstaller, (Join-Path $installDir 'coq-shell.ico') -Force -ErrorAction SilentlyContinue
if ((Test-Path $installDir) -and -not (Get-ChildItem $installDir -Recurse -Force -File)) { Remove-Item $installDir -Recurse -Force }
