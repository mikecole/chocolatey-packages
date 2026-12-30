$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Snow Shot is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'snowshot'
  fileType       = 'exe'
  url64bit       = 'https://github.com/mg-chao/snow-shot/releases/download/v1.10.0_snow-shot/snow-shot-1.10.0-windows-x64-offline.exe'
  checksum64     = 'f05c20e9206ae2a441fda91661ff552159b6c1fce4ebe6bcada8059b1f0a7e0b'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Snow Shot'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.10.0' -and -not $env:ChocolateyForce) {
  Write-Host "Snow Shot $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
