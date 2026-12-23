$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'leafable'
  fileType       = 'exe'
  url64bit       = 'https://hidaydream.cloud/leafable/download/Leafable-Setup-0.2.2.exe'
  checksum64     = 'be2378b349a3efd7b3252363dfba87cec084f865f147a1dc2292d1a20be8faa9'
  checksumType64 = 'sha256'
  silentArgs     = '--quiet'
  validExitCodes = @(0)
  softwareName   = 'Leafable*'
}

# The installer fails with exit code 4 if this folder, where Leafable goes, does not exist yet
New-Item (Join-Path $env:LOCALAPPDATA 'Programs') -ItemType Directory -Force | Out-Null

Install-ChocolateyPackage @packageArgs
