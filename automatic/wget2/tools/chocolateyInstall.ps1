$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Wget2 is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'wget2'
  fileFullPath   = Join-Path $tools 'wget2.exe'
  url64bit       = 'https://github.com/rockdaboot/wget2/releases/download/v2.2.1/wget2.exe'
  checksum64     = 'c65f66842888b878d1fad48294d1372553985b86613f279cf4ed9612c4f80428'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
