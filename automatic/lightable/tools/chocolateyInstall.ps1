$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'lightable'
  fileType       = 'exe'
  url64bit       = 'https://github.com/hesay77-cmyk/lightable/releases/download/v0.9.0/Lightable-Setup-0.9.0.exe'
  checksum64     = '50ebdb0a30d4f7f5785705706bd592bf47199d2156fdc4f02049d929d1b1b479'
  checksumType64 = 'sha256'
  silentArgs     = '--quiet'
  validExitCodes = @(0)
  softwareName   = 'Lightable*'
}

# The installer fails with exit code 4 if this folder, where Lightable goes, does not exist yet
New-Item (Join-Path $env:LOCALAPPDATA 'Programs') -ItemType Directory -Force | Out-Null

Install-ChocolateyPackage @packageArgs
