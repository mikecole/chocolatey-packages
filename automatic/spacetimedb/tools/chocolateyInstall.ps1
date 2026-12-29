$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'SpacetimeDB is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'spacetimedb'
  url64bit       = 'https://github.com/clockworklabs/SpacetimeDB/releases/download/v2.19.0/spacetime-x86_64-pc-windows-msvc.zip'
  checksum64     = '6531adb09cbce0447ff00ae02abfdd95d20725bceb3717bf777c49fa08e9a4ff'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# The makers' own installer names the command spacetime. It starts the server from the same folder.
foreach ($name in 'spacetimedb-cli.exe', 'spacetimedb-standalone.exe') {
  New-Item -ItemType File -Path (Join-Path $tools "$name.ignore") -Force | Out-Null
}
Install-BinFile -Name 'spacetime' -Path (Join-Path $tools 'spacetimedb-cli.exe')
