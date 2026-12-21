$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'CadZinho.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
