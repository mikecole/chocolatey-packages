$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'miniserve is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'miniserve'
  fileFullPath   = Join-Path $tools 'miniserve.exe'
  url64bit       = 'https://github.com/svenstaro/miniserve/releases/download/v0.35.0/miniserve-0.35.0-x86_64-pc-windows-msvc.exe'
  checksum64     = '3229e75b40b3870382d23c9a0ecec880b9bd5f6e49160ce602bb15d00f275b6a'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
