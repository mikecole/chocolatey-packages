$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove only the files the package installed; settings and game saves are in the same folder
$installed = @(Get-Content (Join-Path $toolsDir 'installed-files.txt') -Encoding UTF8 | Where-Object { $_ })
foreach ($file in $installed) {
  if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file -Force }
}

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'DeSmuME.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

$appDir = Split-Path -Parent $installed[0]
if (Test-Path -LiteralPath $appDir) {
  if (Get-ChildItem -LiteralPath $appDir -Recurse -Force -File) {
    Write-Warning "Your DeSmuME settings and game saves were left in $appDir. Delete that folder if you no longer need them."
  } else {
    Remove-Item -LiteralPath $appDir -Recurse -Force
  }
}
