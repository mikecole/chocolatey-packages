$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has OpenResty for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version, which are in a folder with its number
Get-ChildItem -Path $tools -Directory -Filter 'openresty-*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'openresty'
  url64bit       = 'https://github.com/openresty/openresty/releases/download/v1.31.9.1/openresty-windows-x86_64.zip'
  checksum64     = 'cb02a7034f3d483e8b90a49194618158d3fb7af5350703b1610f34361ec09603'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# The command is openresty instead of nginx, which other packages have
$program = @(Get-ChildItem -Path "$tools\openresty-*\nginx.exe")
if ($program.Count -ne 1) { throw 'The download has unexpected contents' }
New-Item "$($program[0].FullName).ignore" -ItemType File -Force | Out-Null
Install-BinFile -Name 'openresty' -Path $program[0].FullName
