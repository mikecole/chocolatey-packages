$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'sqlc is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'sqlc'
  url64bit       = 'https://github.com/sqlc-dev/sqlc/releases/download/v1.32.0/sqlc_1.32.0_windows_amd64.zip'
  checksum64     = '18cd7fc354f8c46fd0a2d1c66c13747793237c3788984706394a2233696bfc57'
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path -Parent $MyInvocation.MyCommand.Definition
}

Install-ChocolateyZipPackage @packageArgs
