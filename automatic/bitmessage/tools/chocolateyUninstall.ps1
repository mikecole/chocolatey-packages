$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Bitmessage.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
