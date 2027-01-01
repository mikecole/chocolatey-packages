$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'llama-swap is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'llama-swap'
  url64bit       = 'https://github.com/mostlygeek/llama-swap/releases/download/v288/llama-swap_288_windows_amd64.zip'
  checksum64     = '7c4434390669c697a52ae9063bc8f931feaa6b881deef47a986d230cb49c606f'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
