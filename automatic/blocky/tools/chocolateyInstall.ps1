$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Blocky is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'blocky'
  url64bit       = 'https://github.com/0xERR0R/blocky/releases/download/v0.39.0/blocky_v0.39.0_Windows_x86_64.zip'
  checksum64     = '67e076f40f3734d96320c1f2f80c88a555b46276aff4c7e9e37b3761bb2453e9'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
