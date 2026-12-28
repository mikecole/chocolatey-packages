$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'mdBook is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'mdbook'
  url64bit       = 'https://github.com/rust-lang/mdBook/releases/download/v0.5.4/mdbook-v0.5.4-x86_64-pc-windows-msvc.zip'
  checksum64     = '8a6b2421aa522de06d746871d2b8fff9c8d71773467e310a4516d2566e7f2de4'
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path -Parent $MyInvocation.MyCommand.Definition
}

Install-ChocolateyZipPackage @packageArgs
