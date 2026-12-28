$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'go-swagger is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'go-swagger'
  fileFullPath   = Join-Path $tools 'swagger.exe'
  url64bit       = 'https://github.com/go-swagger/go-swagger/releases/download/v0.38.0/swagger_windows_amd64.exe'
  checksum64     = '62793eb39ebe0a5dc5b2aa1180132e8c7dd52f532815d40d26c6bba9834a1f6e'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
