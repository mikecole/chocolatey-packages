$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Snow Shot is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'snowshot'
  fileType       = 'exe'
  url64bit       = 'https://github.com/mg-chao/snow-shot/releases/download/v1.10.1_snow-shot/snow-shot-1.10.1-windows-x64-offline.exe'
  checksum64     = '8ac31015ba46a001d0eb82f89db4e5703c28305f2097fac9b52eba64348bd3d4'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Snow Shot'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.10.1' -and -not $env:ChocolateyForce) {
  Write-Host "Snow Shot $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
