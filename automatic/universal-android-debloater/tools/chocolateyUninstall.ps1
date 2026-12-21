$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'UAD-ng.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
