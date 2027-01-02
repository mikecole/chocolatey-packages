$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Prism for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'stoplight-prism'
  fileFullPath   = Join-Path $tools 'prism.exe'
  url64bit       = 'https://github.com/stoplightio/prism/releases/download/v5.15.11/prism-cli-win.exe'
  checksum64     = '0623beac05a1e6500f910fa5d8ec3e466b03968e448379faf568db79cfef6902'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
