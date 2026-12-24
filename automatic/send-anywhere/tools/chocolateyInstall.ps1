$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'send-anywhere'
  fileType       = 'exe'
  url            = 'https://update.send-anywhere.com/downloads/SendAnywhereSetup_1796173468.exe'
  checksum       = 'ecfc7554cf5a17907ccae7a2886d3531d6e1095a0149a89633eb11183e39d221'
  checksumType   = 'sha256'
  url64bit       = 'https://update.send-anywhere.com/downloads/x64/SendAnywhereSetup_1796173468.exe'
  checksum64     = 'a155dcb5eaa823df69843f8106f9c3d9bd04873548bdf6a554331f8d053fd14b'
  checksumType64 = 'sha256'
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'Send Anywhere*'
}

Install-ChocolateyPackage @packageArgs
