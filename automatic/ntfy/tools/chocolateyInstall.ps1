$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ntfy is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version
Get-ChildItem -LiteralPath $tools -Directory -Filter 'ntfy_*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'ntfy'
  url64bit       = 'https://github.com/binwiederhier/ntfy/releases/download/v2.40.0/ntfy_2.40.0_windows_amd64.zip'
  checksum64     = 'e024886827a7d5024186c5db7d2930050792c1773b654f4045a1e2a83daf5fdb'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
