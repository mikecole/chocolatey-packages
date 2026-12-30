$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'pgroll is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'pgroll'
  fileFullPath   = Join-Path $tools 'pgroll.exe'
  url64bit       = 'https://github.com/xataio/pgroll/releases/download/v0.16.3/pgroll.win.amd64.exe'
  checksum64     = '691911916079f9c4343a2b8d107639949cc1de218d6907aeec900811bb48a47a'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
