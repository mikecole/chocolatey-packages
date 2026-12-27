$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

# Chocolatey runs CopyQ's own uninstaller after this
$installed = Get-UninstallRegistryKey -SoftwareName 'CopyQ*' | Where-Object { $_.PSChildName -like '{9DF1F443-*_is1' } | Select-Object -First 1
if ($installed) { Stop-CopyQ (Split-Path -Parent $installed.UninstallString.Trim('"')) }
Remove-Item $appPath -ErrorAction SilentlyContinue
