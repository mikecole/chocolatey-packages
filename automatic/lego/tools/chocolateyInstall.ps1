$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'lego'
  url            = 'https://github.com/go-acme/lego/releases/download/v5.10.3/lego_v5.10.3_windows_386.zip'
  checksum       = '5007a89b448ee72183be5f6aede8e30fd5027f0e50727220e7ba0a497ac78f88'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/go-acme/lego/releases/download/v5.10.3/lego_v5.10.3_windows_amd64.zip'
  checksum64     = '05a5433f6d64b1d8998e9cea2a18c78cbae1741a08ff3e2be4c34d33d88883d3'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
