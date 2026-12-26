$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'oculix'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'OculiX.lnk'
if (Test-Path -LiteralPath $shortcut) { Remove-Item -LiteralPath $shortcut -Force }
