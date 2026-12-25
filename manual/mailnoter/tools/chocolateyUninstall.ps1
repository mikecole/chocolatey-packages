$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'MailNoter.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
