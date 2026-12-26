$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'datacleaner'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'DataCleaner.lnk'
if (Test-Path -LiteralPath $shortcut) { Remove-Item -LiteralPath $shortcut -Force }
