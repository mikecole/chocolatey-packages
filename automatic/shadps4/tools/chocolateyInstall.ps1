$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'shadPS4 is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'shadps4'
  url64bit       = 'https://github.com/shadps4-emu/shadPS4/releases/download/v.0.22.5/shadps4-win64-sdl-0.22.5.zip'
  checksum64     = '9913dae6fb2a9ff8177dd0c3035104eead730107dc99dab432c9d93bc0bf0078'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
