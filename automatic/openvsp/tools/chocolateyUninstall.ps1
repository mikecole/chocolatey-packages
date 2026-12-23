$ErrorActionPreference = 'Stop'

# Chocolatey removes the program's own files with the package folder
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'OpenVSP.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
