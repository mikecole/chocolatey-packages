$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has sshx for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The publisher keeps only the newest version, at a link without a version
$packageArgs = @{
  packageName    = 'sshx'
  url64bit       = 'https://s3.amazonaws.com/sshx/sshx-x86_64-pc-windows-msvc.zip'
  checksum64     = 'e74c7d64bd88469db30956282c24b9e054b7a5fcf2c79785c94e84bf28dd47c6'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
