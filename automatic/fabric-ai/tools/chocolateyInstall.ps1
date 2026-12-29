$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'fabric-ai'
  url            = 'https://github.com/danielmiessler/Fabric/releases/download/v1.4.695/fabric_Windows_i386.zip'
  checksum       = '49fb83a5907dce58cb11e5634dd81c84e8ecdb50afad86994e91d3589e82f2a7'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/danielmiessler/Fabric/releases/download/v1.4.695/fabric_Windows_x86_64.zip'
  checksum64     = 'ef2d55c0e0a2ac0be0fda37034c7290aaab1da906cd56c3b50bb9095ae286a89'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
