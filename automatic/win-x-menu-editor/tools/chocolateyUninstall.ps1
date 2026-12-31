$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Win+X Menu Editor.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
