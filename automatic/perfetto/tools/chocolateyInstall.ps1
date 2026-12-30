$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Perfetto is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'perfetto'
  url64bit       = 'https://github.com/google/perfetto/releases/download/v60.0/windows-amd64.zip'
  checksum64     = '4c9d4e3180da2c6306d4e877ae55ff03877289724ba2f7bb0e87d07a74a8f177'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

# Remove the previous version, because its files can have other names
Get-ChildItem -LiteralPath $tools -Directory -Filter 'windows-amd64' | Remove-Item -Recurse -Force

Install-ChocolateyZipPackage @packageArgs

# Files for debugging Perfetto itself, about 400 MB
Get-ChildItem -LiteralPath $tools -Recurse -Filter '*.pdb' | Remove-Item -Force
