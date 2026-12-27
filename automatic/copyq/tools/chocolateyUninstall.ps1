$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$installed = Get-UninstallRegistryKey -SoftwareName 'CopyQ*' | Where-Object { $_.PSChildName -like '{9DF1F443-*_is1' }
if (-not $installed) { Write-Warning 'CopyQ is already uninstalled' }
foreach ($key in $installed) { Uninstall-CopyQ $key }
Remove-Item $appPath -ErrorAction SilentlyContinue
