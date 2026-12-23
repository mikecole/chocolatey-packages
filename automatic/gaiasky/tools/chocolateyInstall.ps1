$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'gaiasky'
  fileType       = 'exe'
  url64bit       = 'https://gaia.ari.uni-heidelberg.de/gaiasky/releases/4.0.2.c3ba10af6/gaiasky_windows-x64_4_0_2.exe'
  checksum64     = '12bb7e4735ade80abf90bde4d2e424b9c0b5af7e9c352af6abfac146a8db8844'
  checksumType64 = 'sha256'
  silentArgs     = '-q'
  validExitCodes = @(0)
  softwareName   = 'Gaia Sky*'
}

Install-ChocolateyPackage @packageArgs
