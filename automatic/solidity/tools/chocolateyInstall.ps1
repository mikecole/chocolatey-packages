$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'The Solidity compiler is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'solidity'
  fileFullPath   = Join-Path $tools 'solc.exe'
  url64bit       = 'https://github.com/argotorg/solidity/releases/download/v0.9.0/solc-windows.exe'
  checksum64     = 'f8f5135d9efb0f21c4af5bf5cf40b9676dba50636e154c94f7e25497172c5adc'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
