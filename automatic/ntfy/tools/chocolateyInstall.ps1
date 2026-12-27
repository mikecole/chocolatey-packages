$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ntfy is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version
Get-ChildItem -LiteralPath $tools -Directory -Filter 'ntfy_*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'ntfy'
  url64bit       = 'https://github.com/binwiederhier/ntfy/releases/download/v2.39.0/ntfy_2.39.0_windows_amd64.zip'
  checksum64     = '2c1384fcc59da87ef18a4032908f29f01dd94d8a2f5d4a51f3b12e7a427bcaad'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
