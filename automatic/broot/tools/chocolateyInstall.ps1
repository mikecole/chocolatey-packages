$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'broot is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'broot'
  url64bit       = 'https://github.com/Canop/broot/releases/download/v1.63.0/broot_1.63.0.zip'
  checksum64     = 'f13dfbfbeb4069afda24ca336b8869b87266bc3ff439361d02da45d3c5be5d2e'
  checksumType64 = 'sha256'
  specificFolder = 'x86_64-pc-windows-gnu'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
