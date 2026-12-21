$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'UAD-ng.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

$appPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\uad-ng.exe'
if (Test-Path $appPath) { Remove-Item $appPath -Recurse -Force }
