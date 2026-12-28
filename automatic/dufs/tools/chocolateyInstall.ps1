$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Dufs is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'dufs'
  url64bit       = 'https://github.com/sigoden/dufs/releases/download/v0.49.0/dufs-v0.49.0-x86_64-pc-windows-msvc.zip'
  checksum64     = 'c51a2d4e8c7d6a95dba28ea37c83036e1c94a6a8c3c5a31ad656d1eca4bcd4f5'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
