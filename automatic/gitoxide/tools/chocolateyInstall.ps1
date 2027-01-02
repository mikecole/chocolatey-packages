$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'gitoxide'
  url            = 'https://github.com/GitoxideLabs/gitoxide/releases/download/v0.63.0/gitoxide-max-v0.63.0-i686-pc-windows-msvc.zip'
  checksum       = '35d3fc449503645cc82ccd7cba60214d2937a44c8e1700e6a5b578f29db32fa5'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/GitoxideLabs/gitoxide/releases/download/v0.63.0/gitoxide-max-v0.63.0-x86_64-pc-windows-msvc.zip'
  checksum64     = 'ea0c95bfe214e8a8dd8a4c70e448873fc77b72e348d2e7d81f5d3875bb79fdef'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
