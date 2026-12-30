$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'skim is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'skim'
  url64bit       = 'https://github.com/skim-rs/skim/releases/download/v6.0.1/skim-x86_64-pc-windows-msvc.zip'
  checksum64     = '47031ca05083cd96e7a8d5219b723e3426c5f1c7494eee5a0990522e19f18f60'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
