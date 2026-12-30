$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'ttyd is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'ttyd'
  fileFullPath   = Join-Path $tools 'ttyd.exe'
  url64bit       = 'https://github.com/tsl0922/ttyd/releases/download/1.7.7/ttyd.win32.exe'
  checksum64     = 'e33a27501b10b96981335bcba938b1145c7f52551a343e72160f00ab71832b37'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
