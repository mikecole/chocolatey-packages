$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'lando'
  fileFullPath   = Join-Path $toolsDir 'lando.exe'
  url64bit       = 'https://github.com/lando/core/releases/download/v3.27.0/lando-win-x64-v3.27.0.exe'
  checksum64     = 'b27b9fb054f3337fedda3da11323e99f4f99e80dc061d9676fd83351e4ddaba3'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
