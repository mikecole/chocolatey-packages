$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'swc'
  fileFullPath   = Join-Path $tools 'swc.exe'
  url            = 'https://github.com/swc-project/swc/releases/download/v1.16.32/swc-win32-ia32-msvc.exe'
  checksum       = '9dc03451a714e955cdd6b2b87d62bca9ccbb6fa343d11044c829d0e48ad5370e'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/swc-project/swc/releases/download/v1.16.32/swc-win32-x64-msvc.exe'
  checksum64     = '3afb51a0ca5a60646f74aba73c6aff7b26e4d1c802a616987d4407449293bfe3'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
