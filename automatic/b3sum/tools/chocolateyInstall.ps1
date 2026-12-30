$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'b3sum is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'b3sum'
  fileFullPath   = Join-Path $tools 'b3sum.exe'
  url64bit       = 'https://github.com/BLAKE3-team/BLAKE3/releases/download/1.8.9/b3sum_windows_x64_bin.exe'
  checksum64     = '0c38bcc3dd1ead6a421bec85718216c542bd347c22bd00dde9972760f84ab9d1'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
