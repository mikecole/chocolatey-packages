$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ast-grep'
  url            = 'https://github.com/ast-grep/ast-grep/releases/download/0.51.5/app-i686-pc-windows-msvc.zip'
  checksum       = '89e59bfa3a67e3b17e25d3c187fb2fad1965d90d9b8da2251eef3696e74f5e9f'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/ast-grep/ast-grep/releases/download/0.51.5/app-x86_64-pc-windows-msvc.zip'
  checksum64     = '05b789212b377fe3f22cb4601b0aca2a03b29ab5e7dc94fdb477bcf8165bfe3c'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
