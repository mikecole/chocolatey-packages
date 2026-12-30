$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName  = 'komga'
  fileFullPath = Join-Path $tools 'komga.jar'
  url          = 'https://github.com/gotson/komga/releases/download/1.30.3/komga-1.30.3.jar'
  checksum     = 'd24bd97ef38fa3ce12d1afac321433a496c462bce28964f33346df366b578c69'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

Install-BinFile -Name 'komga' -Path (Join-Path $tools 'komga.cmd')
