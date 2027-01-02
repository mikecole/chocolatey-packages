$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has clangd for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'clangd'
  url64bit       = 'https://github.com/clangd/clangd/releases/download/23.1.0/clangd-windows-23.1.0.zip'
  checksum64     = '23412a240756a162e7b98a282f36aa2a23a88db5ce16a0cbc4fef7253768c810'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
