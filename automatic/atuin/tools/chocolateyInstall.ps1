$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Atuin is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'atuin'
  url64bit       = 'https://github.com/atuinsh/atuin/releases/download/v18.29.0/atuin-x86_64-pc-windows-msvc.zip'
  checksum64     = '6a3e95c13e06f3c9e9fbffe5c8c1c505af202943b88dbcc7be4e1d97f661b343'
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path -Parent $MyInvocation.MyCommand.Definition
}

Install-ChocolateyZipPackage @packageArgs
