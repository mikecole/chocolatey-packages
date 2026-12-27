$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Wasmtime is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version
Get-ChildItem -LiteralPath $tools -Directory -Filter 'wasmtime-v*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'wasmtime'
  url64bit       = 'https://github.com/bytecodealliance/wasmtime/releases/download/v52.0.1/wasmtime-v52.0.1-x86_64-windows.zip'
  checksum64     = '7dd398f6c5347d5f0b421fb13c3805ee0e1c08198d2fc499cdcedb539bb986c6'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
