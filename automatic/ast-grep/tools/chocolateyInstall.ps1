$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ast-grep'
  url            = 'https://github.com/ast-grep/ast-grep/releases/download/0.51.4/app-i686-pc-windows-msvc.zip'
  checksum       = 'a8215778a9333abecedd63e55a2b85170821abb19b131f0b0a0963c00f0818d8'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/ast-grep/ast-grep/releases/download/0.51.4/app-x86_64-pc-windows-msvc.zip'
  checksum64     = '815abb95d923b4468dc5cae419b8e5af337de2622711cff51545539294114295'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
