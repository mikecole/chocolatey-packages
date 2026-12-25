$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'PuTTie.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
