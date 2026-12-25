$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'regshot-advanced' -Path (Join-Path $toolsDir 'Regshot-x64-Unicode-dbg.exe')

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Regshot Advanced.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# The settings can have changed since the install, and Chocolatey leaves changed files behind
Remove-Item (Join-Path $toolsDir 'regshot.ini') -Force -ErrorAction SilentlyContinue
