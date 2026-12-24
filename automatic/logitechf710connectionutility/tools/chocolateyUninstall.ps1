$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Logitech F710 Connection Utility.lnk'
Remove-Item -LiteralPath $shortcut -Force -ErrorAction SilentlyContinue
