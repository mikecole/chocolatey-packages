$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Stalwart is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'stalwart'
  url64bit       = 'https://github.com/stalwartlabs/stalwart/releases/download/v1.4.0/stalwart-x86_64-pc-windows-msvc.zip'
  checksum64     = '98a093145e91a0b6ea7ed08c3d82b842ef4cfeee99538241ad41c8ec3ac84464'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
