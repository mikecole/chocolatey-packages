$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'WhatsApp Desktop (unofficial).lnk'
Remove-Item -LiteralPath $shortcut -Force -ErrorAction SilentlyContinue
