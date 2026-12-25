$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Loom is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '0.394.0'
$installed = Get-UninstallRegistryKey -SoftwareName 'Loom*' | Where-Object { $_.UninstallString -match '\\Uninstall Loom\.exe' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "Loom $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'loom-desktop'
  fileType       = 'exe'
  url64bit       = 'https://packages.loom.com/desktop-packages/Loom%20Setup%200.394.0.exe'
  checksum64     = '6b14717345e335068da9f88ecb0b4eef58c05b495d3d553e0bcf3740b140cfa3'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Loom*'
}

Install-ChocolateyPackage @packageArgs
