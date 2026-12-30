$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'hatch'
  url            = 'https://github.com/pypa/hatch/releases/download/hatch-v1.18.2/hatch-i686-pc-windows-msvc.zip'
  checksum       = 'eb9c29dc5df9050eed9a12a62bc6d6108d42aeebf45fed3e36e5ccb7e6690bd0'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/pypa/hatch/releases/download/hatch-v1.18.2/hatch-x86_64-pc-windows-msvc.zip'
  checksum64     = 'dd675c427238236769d3cf5849558dc92ffdb3a20544f4f5b6fa3ab43b1350a6'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
