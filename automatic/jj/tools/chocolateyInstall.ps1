$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Jujutsu is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'jj'
  url64bit       = 'https://github.com/jj-vcs/jj/releases/download/v0.48.0/jj-v0.48.0-x86_64-pc-windows-msvc.zip'
  checksum64     = 'aa752a2ec0f9c71495b7f8a2aaf26c0f5569597a2dcd42b9172089e2da4ca6c5'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
