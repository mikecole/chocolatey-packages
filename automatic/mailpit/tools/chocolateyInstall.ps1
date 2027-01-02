$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Mailpit is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'mailpit'
  url64bit       = 'https://github.com/axllent/mailpit/releases/download/v1.35.2/mailpit-windows-amd64.zip'
  checksum64     = '34e63e5d6735f12c5dd9d65ed96806a86bd25dcca137b6fbc69908ef5c16f7e4'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
