$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Startup Delayer is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '4.0.37'
$installed = Get-UninstallRegistryKey -SoftwareName 'Startup Delayer*' | Where-Object { $_.PSChildName -eq 'StartupDelayer4' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "Startup Delayer $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'startupdelayer'
  fileType       = 'exe'
  url64bit       = 'https://downloads.startupdelayer.com/StartupDelayer4-win-Setup.exe'
  checksum64     = '53306455857f7673b9f2ccaa3d32d5d9e5f7862b16e3ebe354482da2e13b2cbc'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'Startup Delayer*'
}

Install-ChocolateyPackage @packageArgs
