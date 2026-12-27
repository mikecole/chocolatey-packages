$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'TinyGo is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version
Get-ChildItem -LiteralPath $tools -Directory -Filter 'tinygo' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'tinygo'
  url64bit       = 'https://github.com/tinygo-org/tinygo/releases/download/v0.45.0/tinygo0.45.0.windows-amd64.zip'
  checksum64     = '62c5b0d032720efe67832ae1a54224971d9acd82ac5a3e2f314dcf72d3206e0e'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
