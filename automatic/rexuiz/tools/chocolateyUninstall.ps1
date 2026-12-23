$ErrorActionPreference = 'Stop'

# Chocolatey removes the game's own files with the package folder
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Rexuiz.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
