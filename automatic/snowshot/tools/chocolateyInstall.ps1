$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Snow Shot is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'snowshot'
  fileType       = 'exe'
  url64bit       = 'https://github.com/mg-chao/snow-shot/releases/download/v1.10.2_snow-shot/snow-shot-1.10.2-windows-x64-offline.exe'
  checksum64     = 'bab302207cf9035833648ab700143be9f99c53d2e72c6a3914e07b3d63b80c7f'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Snow Shot'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.10.2' -and -not $env:ChocolateyForce) {
  Write-Host "Snow Shot $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
