$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$packageArgs = @{
  packageName  = 'hfsexplorer'
  fileFullPath = "$env:TEMP\hfsexplorer\$env:ChocolateyPackageVersion\hfsexplorerInstall.exe"
  url          = 'https://github.com/unsound/hfsexplorer/releases/download/hfsexplorer-2026.4.9/hfsexplorer-2026.4.9-setup.exe'
  checksum     = 'e49d5d0770bb17220cf11db2365a2307ad1d82eeab1f3ced1d6c0d0853b8a599'
  checksumType = 'sha256'
}
$installer = Get-ChocolateyWebFile @packageArgs

$silentArgs = '/S'
$installed = Get-HFSExplorerKey | Select-Object -First 1
if ($installed) {
  Write-Host "Removing $($installed.DisplayName) first"
  $silentArgs += " /D=$(Split-Path -Parent $installed.UninstallString.Trim('"'))"   # must be last, without quotes
  Uninstall-HFSExplorer $installed
}

Install-ChocolateyInstallPackage -PackageName 'hfsexplorer' -FileType 'exe' -SilentArgs $silentArgs -File $installer -ValidExitCodes @(0)
