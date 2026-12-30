$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'skim is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'skim'
  url64bit       = 'https://github.com/skim-rs/skim/releases/download/v6.0.0/skim-x86_64-pc-windows-msvc.zip'
  checksum64     = '349997fcb8d20e907369f5322683ab6faa644ddcf13e32bc3a6f1078d229a49c'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
