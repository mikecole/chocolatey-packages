$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Buf is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'buf'
  fileFullPath   = Join-Path $tools 'buf.exe'
  url64bit       = 'https://github.com/bufbuild/buf/releases/download/v1.76.0/buf-Windows-x86_64.exe'
  checksum64     = 'afa9d3ec29d0cfe48b6e93470b77391fe2416c24ed6428a39840fe55f1361a74'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
