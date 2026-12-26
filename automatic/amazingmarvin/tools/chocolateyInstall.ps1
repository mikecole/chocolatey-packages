$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Amazing Marvin is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '1.72.1'
$installed = Get-UninstallRegistryKey -SoftwareName 'Marvin *' | Where-Object { $_.UninstallString -match '\\Uninstall Marvin\.exe' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "Amazing Marvin $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'amazingmarvin'
  fileType       = 'exe'
  url64bit       = 'https://s3.amazonaws.com/amazingmarvin/Marvin%20Setup%201.72.1.exe'
  checksum64     = 'bbb11a022e5fc7138ad528b22cec1dccb53764b992f21e8742ef26b01ea70b4f'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Marvin *'
}

Install-ChocolateyPackage @packageArgs
