$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'bitfocus-companion'
  fileType       = 'exe'
  url64bit       = 'https://cf-pub.bitfocus.io/companion/companion/companion-win64-5.1.5-10077-stable-16804076de.exe'
  checksum64     = '3dee93b807f62f20f1f04a809a4fbb31920a20bffff6c2e25a5056548a5d1198'
  checksumType64 = 'sha256'
  # /allusers: do not leave the choice to the installer
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'Companion*'
}

Install-ChocolateyPackage @packageArgs
