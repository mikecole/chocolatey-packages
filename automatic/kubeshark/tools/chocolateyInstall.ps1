$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Kubeshark is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'kubeshark'
  fileFullPath   = Join-Path $tools 'kubeshark.exe'
  url64bit       = 'https://github.com/kubeshark/kubeshark/releases/download/v53.7.0/kubeshark.exe'
  checksum64     = 'b13d53799054dfca4bc0ad5f98fb3f92950bc8e413fd572432361c5175670731'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
