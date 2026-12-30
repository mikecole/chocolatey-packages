$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'chsrc'
  fileFullPath   = Join-Path $tools 'chsrc.exe'
  url            = 'https://github.com/RubyMetric/chsrc/releases/download/v0.2.8/chsrc-x86-windows.exe'
  checksum       = '6ac6729479979f5763e49d6437f2c4ce48b1ec92ab0af8db5167d01e17f88059'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/RubyMetric/chsrc/releases/download/v0.2.8/chsrc-x64-windows.exe'
  checksum64     = 'cac8478ede97a3b6c2baef35f23ee9b54222758d6bfc6ed60a23ab6391396930'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
