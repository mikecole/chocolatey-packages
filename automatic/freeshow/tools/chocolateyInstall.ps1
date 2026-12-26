$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'freeshow'
  fileType       = 'exe'
  url64bit       = 'https://github.com/ChurchApps/FreeShow/releases/download/v1.6.8/FreeShow-1.6.8-x64.exe'
  checksum64     = '5ef2c4ef086689ff3bffb79af0bd73bf0b8fff5c23e8b083b3382cda6e84bc06'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'FreeShow*'
}

# FreeShow updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.6.8' -and -not $env:ChocolateyForce) {
  Write-Host "FreeShow $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
