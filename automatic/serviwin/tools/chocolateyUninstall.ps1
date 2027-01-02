$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'ServiWin.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
