$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'arthas'
  url           = 'https://github.com/alibaba/arthas/releases/download/arthas-all-4.3.6/arthas-bin.zip'
  checksum      = 'ee587dfa745e2374c6f3d96e21ce14d2b2ba3686141349075291864716f2130c'
  checksumType  = 'sha256'
  unzipLocation = Join-Path $tools 'arthas'
}

Install-ChocolateyZipPackage @packageArgs

Install-BinFile -Name 'arthas' -Path (Join-Path $tools 'arthas.cmd')
