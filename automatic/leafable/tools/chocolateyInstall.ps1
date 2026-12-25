$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'leafable'
  fileType       = 'exe'
  url64bit       = 'https://github.com/hesay77-cmyk/leafable/releases/download/v0.2.3/Leafable-Setup-0.2.3.exe'
  checksum64     = '3d57bcc929575dc3796174ebcdfb96de3fdc0344667e5eb5009f7baab4c837f9'
  checksumType64 = 'sha256'
  silentArgs     = '--quiet'
  validExitCodes = @(0)
  softwareName   = 'Leafable*'
}

# The installer fails with exit code 4 if this folder, where Leafable goes, does not exist yet
New-Item (Join-Path $env:LOCALAPPDATA 'Programs') -ItemType Directory -Force | Out-Null

Install-ChocolateyPackage @packageArgs
