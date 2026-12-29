$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'easytier'
  url            = 'https://github.com/EasyTier/EasyTier/releases/download/v2.7.2/easytier-windows-i686-v2.7.2.zip'
  checksum       = 'fa4e73a8aa40fe1f5200370949787e2fee574b90bb974bd322c74c3f1ea6634a'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/EasyTier/EasyTier/releases/download/v2.7.2/easytier-windows-x86_64-v2.7.2.zip'
  checksum64     = 'db80fa6721df18cd2a11df9a9ee5061fc39d6ce2ffca005f213eb2b5d9c8bc95'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
