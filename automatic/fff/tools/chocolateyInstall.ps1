$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'fff is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'fff'
  fileFullPath   = Join-Path $tools 'fff-mcp.exe'
  url64bit       = 'https://github.com/dmtrKovalenko/fff/releases/download/v0.12.1/fff-mcp-x86_64-pc-windows-msvc.exe'
  checksum64     = 'e59f1778e0e7efc2acf237c97fcdcc12dd8757c44052c1cf9bfa28ad53745657'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
