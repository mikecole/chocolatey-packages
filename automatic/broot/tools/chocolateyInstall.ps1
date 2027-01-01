$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'broot is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'broot'
  url64bit       = 'https://github.com/Canop/broot/releases/download/v1.64.0/broot_1.64.0.zip'
  checksum64     = 'f7f0596c71fb4de5e46d308ce6c629ca6ff369ea08587ff51ff57a0529083717'
  checksumType64 = 'sha256'
  specificFolder = 'x86_64-pc-windows-gnu'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
