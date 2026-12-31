$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has htmlq for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'htmlq'
  url64bit       = 'https://github.com/mgdm/htmlq/releases/download/v0.4.0/htmlq-x86_64-windows.zip'
  checksum64     = '58b9bb55279da2a58acd1465e0448cc9556e280f8208f60a5f669b2bd4617005'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
