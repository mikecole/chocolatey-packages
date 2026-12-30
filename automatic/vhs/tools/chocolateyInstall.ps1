$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'vhs'
  url            = 'https://github.com/charmbracelet/vhs/releases/download/v2.0.1/vhs_2.0.1_Windows_i386.zip'
  checksum       = 'aa192c655cdbc397339a8a0d8ed698a36224232277c487fac15fa46ac9e57c8f'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/charmbracelet/vhs/releases/download/v2.0.1/vhs_2.0.1_Windows_x86_64.zip'
  checksum64     = 'b2177702508861425704e7ee8d1bc815f6f4dbd98267030ad06fa0491cedd077'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

# Remove the previous version, because its files can have other names
Get-ChildItem -LiteralPath $tools -Directory -Filter 'vhs_*' | Remove-Item -Recurse -Force

Install-ChocolateyZipPackage @packageArgs
