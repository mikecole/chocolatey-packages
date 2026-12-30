$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName  = 'ktlint'
  fileFullPath = Join-Path $tools 'ktlint.jar'
  url          = 'https://github.com/ktlint/ktlint/releases/download/2.0.0/ktlint'
  checksum     = '863fb449dff3d682a28eef9d00efec86e7da80228a413a11d235eda7472478e5'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

Install-BinFile -Name 'ktlint' -Path (Join-Path $tools 'ktlint.cmd')
