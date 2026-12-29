$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'presenterm'
  url            = 'https://github.com/mfontanini/presenterm/releases/download/v0.16.1/presenterm-0.16.1-i686-pc-windows-msvc.zip'
  checksum       = '7460daa070bf1cf74aae1cdf1aa2661ea3f31ec90b8014ff4ff3fee8573ec06f'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/mfontanini/presenterm/releases/download/v0.16.1/presenterm-0.16.1-x86_64-pc-windows-msvc.zip'
  checksum64     = '301bc9111db499cb79fb305048b1aad56d3fe91b2c713396fed60ec0c1d2c90c'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
