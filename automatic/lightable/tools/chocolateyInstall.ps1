$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'lightable'
  fileType       = 'exe'
  url64bit       = 'https://hidaydream.cloud/lightable/download/Lightable-Setup-0.8.8.exe'
  checksum64     = 'a56cf765a635e5b79e05c33b57c3b7c14c168458d573d8d74c944e9c0e7117a0'
  checksumType64 = 'sha256'
  silentArgs     = '--quiet'
  validExitCodes = @(0)
  softwareName   = 'Lightable*'
}

# The installer fails with exit code 4 if this folder, where Lightable goes, does not exist yet
New-Item (Join-Path $env:LOCALAPPDATA 'Programs') -ItemType Directory -Force | Out-Null

Install-ChocolateyPackage @packageArgs
