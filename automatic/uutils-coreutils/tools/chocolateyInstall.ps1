$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the files of the previous version
Get-ChildItem -LiteralPath $tools -Directory -Filter 'coreutils-*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'uutils-coreutils'
  url            = 'https://github.com/uutils/coreutils/releases/download/0.13.0/coreutils-0.13.0-i686-pc-windows-msvc.zip'
  checksum       = 'ece3c5f117143904e3864b1f59895cd38951525246d7a5e4f0cb1a40852a7c33'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/uutils/coreutils/releases/download/0.13.0/coreutils-0.13.0-x86_64-pc-windows-msvc.zip'
  checksum64     = 'a91c36e1abc911d47a835877f58bac9ac5ad00f01a1fb076d1012a2f39b4c8d0'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# The 64-bit download also has a program for each command. Only add coreutils.exe to the command line, because the others
# have the same names as commands of Windows and of other packages
Get-ChildItem -LiteralPath $tools -Filter '*.exe' -Recurse | Where-Object { $_.Name -ne 'coreutils.exe' } |
  ForEach-Object { New-Item -ItemType File -Path "$($_.FullName).ignore" -Force | Out-Null }
