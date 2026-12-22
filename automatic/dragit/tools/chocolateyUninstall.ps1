$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Dragit.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
