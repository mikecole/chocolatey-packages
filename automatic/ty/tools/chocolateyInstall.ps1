$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ty is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ty'
  url64bit       = 'https://github.com/astral-sh/ty/releases/download/1.5.0/ty-x86_64-pc-windows-msvc.zip'
  checksum64     = '6178f2e7631fff8021a6cdcb89a0720ea5139c73a90c765988e75d6fbba5da41'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
