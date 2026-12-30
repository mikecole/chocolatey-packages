$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'zizmor is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'zizmor'
  url64bit       = 'https://github.com/zizmorcore/zizmor/releases/download/v1.34.0/zizmor-x86_64-pc-windows-msvc.zip'
  checksum64     = 'c80588cb3a9e2babd751f8eb0af2952b1e678b663ad35b0e75a67042514b76ba'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
