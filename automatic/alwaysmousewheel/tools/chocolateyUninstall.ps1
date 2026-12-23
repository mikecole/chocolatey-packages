$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'AlwaysMouseWheel.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
