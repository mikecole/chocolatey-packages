$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Evernote2Onenote.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
