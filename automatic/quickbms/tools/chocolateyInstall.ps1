$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'quickbms'
  url           = 'https://aluigi.altervista.org/papers/quickbms.zip'
  checksum      = 'b9d4f9efb55692994cd42a491cfea11f86e3375a618b9bd771583ce40ddb3828'
  checksumType  = 'sha256'
  unzipLocation = $tools
}

Install-ChocolateyZipPackage @packageArgs
