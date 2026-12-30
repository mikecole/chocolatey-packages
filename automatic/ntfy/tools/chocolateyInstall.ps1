$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ntfy is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version
Get-ChildItem -LiteralPath $tools -Directory -Filter 'ntfy_*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'ntfy'
  url64bit       = 'https://github.com/binwiederhier/ntfy/releases/download/v2.41.0/ntfy_2.41.0_windows_amd64.zip'
  checksum64     = '7e8a89c1845a32982411aaee426c19cae41c04ba3e558837ed0e7af40a641973'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
