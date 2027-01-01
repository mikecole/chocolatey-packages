$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Blur Auto Clicker is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'blur-autoclicker'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Blur009/Blur-AutoClicker/releases/download/v3.10.3/BlurAutoClicker_3.10.3_x64-setup.exe'
  checksum64     = '5efa97433efd17ae099343cc49292d89e6b66d5c84ae16a60dc2c6a003dc2c0c'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'BlurAutoClicker'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.10.3' -and -not $env:ChocolateyForce) {
  Write-Host "Blur Auto Clicker $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
