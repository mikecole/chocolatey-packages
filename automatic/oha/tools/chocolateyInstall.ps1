$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'oha is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'oha'
  fileFullPath   = Join-Path $tools 'oha.exe'
  url64bit       = 'https://github.com/hatoo/oha/releases/download/v1.17.0/oha-windows-amd64.exe'
  checksum64     = '3971644690672523c5d998874bef397cbc5d800cb1ba7164882eb7fe8f6027ac'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
