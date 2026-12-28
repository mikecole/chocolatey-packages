$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'aichat'
  url            = 'https://github.com/sigoden/aichat/releases/download/v0.30.0/aichat-v0.30.0-i686-pc-windows-msvc.zip'
  checksum       = 'd5b019fc65cff50f1e97cdd2687f9e4a2af94768c47e0cdd738b9685cfc5ccdc'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/sigoden/aichat/releases/download/v0.30.0/aichat-v0.30.0-x86_64-pc-windows-msvc.zip'
  checksum64     = '89df8c4ccd6dad310ac713eb5d550494ae7fa14722cde346588fab38ff4afd8f'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
