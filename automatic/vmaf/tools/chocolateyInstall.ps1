$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'VMAF is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'vmaf'
  fileFullPath   = Join-Path $tools 'vmaf.exe'
  url64bit       = 'https://github.com/Netflix/vmaf/releases/download/v3.2.1/vmaf.exe'
  checksum64     = '62d3a34f60edce516a97c5eed670f66bea903999d1139c1696fdb6ab22988217'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
