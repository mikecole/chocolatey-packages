$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'llama-swap is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'llama-swap'
  url64bit       = 'https://github.com/mostlygeek/llama-swap/releases/download/v287/llama-swap_287_windows_amd64.zip'
  checksum64     = 'f1ce350c8848e7d88c9437b1e6c5fda0d9d0d71e989ed36254a4b99058ba14b5'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
