$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Orange is only available for 64-bit Windows.' }

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$packageArgs = @{
  packageName    = 'orange3'
  fileFullPath   = "$env:TEMP\orange3\$env:ChocolateyPackageVersion\orange3Install.exe"
  url64bit       = 'https://download.biolab.si/download/files/Orange3-3.41.0-x86_64.exe'
  checksum64     = '9c2f65a00875332e0e99cd1c1c0c73c12d3d93daa3afc7661c66be62eb3c7ee1'
  checksumType64 = 'sha256'
}

$installer = Get-ChocolateyWebFile @packageArgs

# The installer can't update Orange: it mixes the old and the new Python files, and then Orange doesn't
# start. So this removes the old version first, and installs the new one in the same place.
$silentArgs = '/AllUsers /S'
$installed = Get-OrangeKey | Sort-Object { $_.PSPath -notmatch 'HKEY_LOCAL_MACHINE' } | Select-Object -First 1
if ($installed) {
  if ($installed.PSPath -notmatch 'HKEY_LOCAL_MACHINE') { $silentArgs = '/CurrentUser /S' }
  if ($installed.InstallLocation) { $silentArgs += " /D=$($installed.InstallLocation)" }   # must be last, without quotes
  Write-Host "Removing $($installed.DisplayName) first"
  Uninstall-Orange $installed
}

Install-ChocolateyInstallPackage -PackageName 'orange3' -FileType 'exe' -SilentArgs $silentArgs -File $installer -ValidExitCodes @(0)
