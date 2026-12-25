$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Everything.NET.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
