$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'fq is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'fq'
  url64bit       = 'https://github.com/wader/fq/releases/download/v0.18.0/fq_0.18.0_windows_amd64.zip'
  checksum64     = 'b255a2f2716a25132607f235e6cb564659ad037eb8bf48d60815edd82f21758d'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
