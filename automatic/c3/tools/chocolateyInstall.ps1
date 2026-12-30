$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'C3 is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'c3'
  url64bit       = 'https://github.com/c3lang/c3c/releases/download/v0.8.7/c3-windows.zip'
  checksum64     = 'e468785a513925577faa07b34856e3aea0cee7021820ab4f35b220c98722ec63'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

# Remove the previous version, because its files can have other names
Get-ChildItem -LiteralPath $tools -Directory -Filter 'c3' | Remove-Item -Recurse -Force

Install-ChocolateyZipPackage @packageArgs
