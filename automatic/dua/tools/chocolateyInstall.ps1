$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'dua is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'dua'
  url64bit       = 'https://github.com/Byron/dua-cli/releases/download/v3.2.0/dua-v3.2.0-x86_64-pc-windows-msvc.zip'
  checksum64     = '08db5438aafa1fff8cf73eaf67cfb89ce4a164d3b7d0e8357dccd57489bf65db'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

# Remove the previous version, because its files can have other names
Get-ChildItem -LiteralPath $tools -Directory -Filter 'dua-v*' | Remove-Item -Recurse -Force

Install-ChocolateyZipPackage @packageArgs
