$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'go-swagger is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'go-swagger'
  fileFullPath   = Join-Path $tools 'swagger.exe'
  url64bit       = 'https://github.com/go-swagger/go-swagger/releases/download/v0.39.0/swagger_windows_amd64.exe'
  checksum64     = '4b7d529373322d0123447de87647b9652dd8e6768b41667a8443146e61287062'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
