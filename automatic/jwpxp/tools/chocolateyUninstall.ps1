$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'JWPxp.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
