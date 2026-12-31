$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Atuin is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'atuin'
  url64bit       = 'https://github.com/atuinsh/atuin/releases/download/v18.30.1/atuin-x86_64-pc-windows-msvc.zip'
  checksum64     = 'a6726ef0737d9275f02ff1f210f0f0a8a95d2a9609e16aaf98a47bc899a1783e'
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path -Parent $MyInvocation.MyCommand.Definition
}

Install-ChocolateyZipPackage @packageArgs
