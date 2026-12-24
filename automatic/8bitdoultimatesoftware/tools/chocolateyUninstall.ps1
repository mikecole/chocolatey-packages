$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) '8BitDo Ultimate Software.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

$folder = Join-Path (Get-ToolsLocation) '8BitDoUltimateSoftware'
if (Test-Path $folder) { Remove-Item $folder -Recurse -Force }
