$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Immich-Go for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'immich-go'
  url64bit       = 'https://github.com/simulot/immich-go/releases/download/v0.32.0/immich-go_Windows_x86_64.zip'
  checksum64     = '37326f95d6654f7f67a5fde3263e96aa8f9cf288dcbb9a2164aafae0aaa144af'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
