$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'QuickTextPaste.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
