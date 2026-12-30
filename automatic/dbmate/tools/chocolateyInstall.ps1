$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'dbmate is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'dbmate'
  fileFullPath   = Join-Path $tools 'dbmate.exe'
  url64bit       = 'https://github.com/amacneil/dbmate/releases/download/v2.39.0/dbmate-windows-amd64.exe'
  checksum64     = '749b5263f0abd2c7767413890f58c1712ab450558fd8c09a9f9f4affb958398a'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
