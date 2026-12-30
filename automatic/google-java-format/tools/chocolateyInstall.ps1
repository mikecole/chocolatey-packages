$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'google-java-format is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'google-java-format'
  fileFullPath   = Join-Path $tools 'google-java-format.exe'
  url64bit       = 'https://github.com/google/google-java-format/releases/download/v2.0.0/google-java-format_windows-x86-64.exe'
  checksum64     = '6e757021d3b5a8133ca3b5b1915c4cf38dc46ad0886bc9059fcc2ccb7b6036e5'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
