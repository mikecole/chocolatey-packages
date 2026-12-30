$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Luau is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'luau'
  url64bit       = 'https://github.com/luau-lang/luau/releases/download/0.751/luau-windows.zip'
  checksum64     = '07381c4c45006cbf4e26082729163ad89a7dea41430430c5dbb1322ab99e1752'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
