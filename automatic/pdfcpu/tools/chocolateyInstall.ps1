$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'pdfcpu'
  url            = 'https://github.com/pdfcpu/pdfcpu/releases/download/v0.16.4/pdfcpu_0.16.4_Windows_i386.zip'
  checksum       = '65c6881d7a03978d15ba9321ece8cb4114784d30c1a3ce3627a1670c7ba5aef0'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/pdfcpu/pdfcpu/releases/download/v0.16.4/pdfcpu_0.16.4_Windows_x86_64.zip'
  checksum64     = 'faf6c51d6f54d96a8c1ad5beee02143460b8ae97bd9630cbab1a253adaa43558'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
