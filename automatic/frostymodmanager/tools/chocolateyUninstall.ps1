$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Frosty Mod Manager.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# Remove only the files the package installed; the user's mods are in the same folder.
# The first line is the install folder, the rest are paths inside it.
$appDir, $files = @(Get-Content (Join-Path $toolsDir 'installed-files.txt') -Encoding UTF8 | Where-Object { $_ })
foreach ($file in $files) {
  $path = Join-Path $appDir $file
  if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
}

if (Test-Path -LiteralPath $appDir) {
  if (Get-ChildItem -LiteralPath $appDir -Recurse -Force -File) {
    Write-Warning "Your mods and other files were left in $appDir. Delete that folder if you no longer need them."
  } else {
    Remove-Item -LiteralPath $appDir -Recurse -Force
  }
}
