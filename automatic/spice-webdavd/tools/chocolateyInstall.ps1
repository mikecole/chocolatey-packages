$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'spice-webdavd'
  fileType       = 'msi'
  url            = 'https://www.spice-space.org/download/windows/spice-webdavd/spice-webdavd-x86-2.4.msi'
  checksum       = '6b267fde65e0b9d26a5a5b89ec5bfb0b980b4adca4ffb933d407118f17dce5ac'
  checksumType   = 'sha256'
  url64bit       = 'https://www.spice-space.org/download/windows/spice-webdavd/spice-webdavd-x64-2.4.msi'
  checksum64     = 'f278c17fca6b129eb5c9a46b8634af2ecfaf3bca8903eb9a5c7874f0e45f82b9'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\spice-webdavd.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Spice webdavd*'
}

Install-ChocolateyPackage @packageArgs
