$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'FileTool.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
