$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName  = 'karate'
  fileFullPath = Join-Path $tools 'karate.jar'
  url          = 'https://github.com/karatelabs/karate/releases/download/v2.1.5/karate-2.1.5.jar'
  checksum     = 'bf373d57adca60646ffc88c85c1e17a790a14a2993ba4c031c61009979fba19b'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

Install-BinFile -Name 'karate' -Path (Join-Path $tools 'karate.cmd')
