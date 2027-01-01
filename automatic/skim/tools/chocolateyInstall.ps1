$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'skim is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'skim'
  url64bit       = 'https://github.com/skim-rs/skim/releases/download/v6.1.0/skim-x86_64-pc-windows-msvc.zip'
  checksum64     = 'edc4db735637cc1e832e9eb088d485451cd3406297a9a144e00b1dd038e201da'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
