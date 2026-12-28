$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'genact is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'genact'
  fileFullPath   = Join-Path $tools 'genact.exe'
  url64bit       = 'https://github.com/svenstaro/genact/releases/download/v1.6.0/genact-1.6.0-x86_64-pc-windows-msvc.exe'
  checksum64     = '3cb0c7059786e8110d837675f0ec9a2178609c56f3b1aa1d2b773f8cb9bcfb61'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
