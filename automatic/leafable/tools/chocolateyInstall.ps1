$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'leafable'
  fileType       = 'exe'
  url64bit       = 'https://github.com/hesay77-cmyk/leafable/releases/download/v0.2.4/Leafable-Setup-0.2.4.exe'
  checksum64     = '8b736e8cf530359ca0cd220b816a61bcf93d529264e9ced62b8771070fd396a2'
  checksumType64 = 'sha256'
  silentArgs     = '--quiet'
  validExitCodes = @(0)
  softwareName   = 'Leafable*'
}

# The installer fails with exit code 4 if this folder, where Leafable goes, does not exist yet
New-Item (Join-Path $env:LOCALAPPDATA 'Programs') -ItemType Directory -Force | Out-Null

Install-ChocolateyPackage @packageArgs
