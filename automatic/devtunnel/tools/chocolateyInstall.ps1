$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Dev Tunnels is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'devtunnel'
  fileFullPath   = Join-Path $tools 'devtunnel.exe'
  url64bit       = 'https://tunnelsassetsprod.blob.core.windows.net/cli/1.0.2214+1f0bfebb14/devtunnel.exe'
  checksum64     = 'bbe17882bed44487a9404d04fa12ae46ddaebe5f51b634d6b57b8be98cc2842a'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
