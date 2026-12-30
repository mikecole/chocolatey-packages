$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'jid'
  url            = 'https://github.com/simeji/jid/releases/download/v1.1.3/jid_windows_386.zip'
  checksum       = '30de0faeca062a383e1b2132ee3566cb38f5f404ada42afc8894a3cefd66435e'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/simeji/jid/releases/download/v1.1.3/jid_windows_amd64.zip'
  checksum64     = '02153d3edae1ec7bfdcfb21de5904469fac75cbbac8f6199639d31b69c8aef3b'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
