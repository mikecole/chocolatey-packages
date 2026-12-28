$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'lightable'
  fileType       = 'exe'
  url64bit       = 'https://github.com/hesay77-cmyk/lightable/releases/download/v0.10.0/Lightable-Setup-0.10.0.exe'
  checksum64     = '93dc61834dc0ec2f1805b1ed35bdbb0c8d4f4bd9037ed6c89f03e9de2a0da3f4'
  checksumType64 = 'sha256'
  silentArgs     = '--quiet'
  validExitCodes = @(0)
  softwareName   = 'Lightable*'
}

# The installer fails with exit code 4 if this folder, where Lightable goes, does not exist yet
New-Item (Join-Path $env:LOCALAPPDATA 'Programs') -ItemType Directory -Force | Out-Null

Install-ChocolateyPackage @packageArgs
