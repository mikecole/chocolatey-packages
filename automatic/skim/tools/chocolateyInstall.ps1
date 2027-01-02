$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'skim is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'skim'
  url64bit       = 'https://github.com/skim-rs/skim/releases/download/v6.1.1/skim-x86_64-pc-windows-msvc.zip'
  checksum64     = 'f0e435728e29895dabd68be63395cd9bff9dd53c42b2a7245216939b0ce7c7be'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
