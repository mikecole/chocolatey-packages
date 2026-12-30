$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Atuin is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'atuin'
  url64bit       = 'https://github.com/atuinsh/atuin/releases/download/v18.30.0/atuin-x86_64-pc-windows-msvc.zip'
  checksum64     = '8b16acf8c00b43761f73887682e03fc505ad0f91763886552361a6123da9cc9c'
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path -Parent $MyInvocation.MyCommand.Definition
}

Install-ChocolateyZipPackage @packageArgs
