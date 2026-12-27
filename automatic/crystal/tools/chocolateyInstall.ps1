$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Crystal is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'crystal'
  url64bit       = 'https://github.com/crystal-lang/crystal/releases/download/1.22.3/crystal-1.22.3-windows-x86_64-msvc-unsupported.zip'
  checksum64     = '23342bbff1c60ec3cf4e2ffb0111fb842d5de71a0d7706f8df62985d709b7b78'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
