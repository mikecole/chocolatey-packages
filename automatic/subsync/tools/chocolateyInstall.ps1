$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'subsync'
  fileType       = 'msi'
  url64bit       = 'https://github.com/sc0ty/subsync/releases/download/0.17/subsync-0.17.0-amd64.msi'
  checksum64     = '6288f178565ab7c3823a6cb5c022d9b861e42207ed7dc8da385f0aa26a4d5882'
  checksumType64 = 'sha256'
  silentArgs     = '/qn /norestart'
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Subtitle Speech Synchronizer'
}

Install-ChocolateyPackage @packageArgs
