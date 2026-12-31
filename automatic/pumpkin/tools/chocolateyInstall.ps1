$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Pumpkin for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'pumpkin'
  fileFullPath   = Join-Path $tools 'pumpkin.exe'
  url64bit       = 'https://github.com/Pumpkin-MC/Pumpkin/releases/download/0.3.1%2B26.4.1-26.70/pumpkin-X64-Windows.exe'
  checksum64     = '092e9b125b565419c14ed9e207eb96dfe73f259f34e47bdca14d68bc29256d26'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
