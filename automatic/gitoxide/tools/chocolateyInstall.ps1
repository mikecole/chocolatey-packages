$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'gitoxide'
  url            = 'https://github.com/GitoxideLabs/gitoxide/releases/download/v0.62.0/gitoxide-max-v0.62.0-i686-pc-windows-msvc.zip'
  checksum       = '9380bdf991bf57109ab54bcc42df9b8a914610932d5702323646f0ce8a6d1e79'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/GitoxideLabs/gitoxide/releases/download/v0.62.0/gitoxide-max-v0.62.0-x86_64-pc-windows-msvc.zip'
  checksum64     = '8e808d647f69346d91cc9c6c405febd5b34723f71ccdcfa2020d8192d48836f7'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
