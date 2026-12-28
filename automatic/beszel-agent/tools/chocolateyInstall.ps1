$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'The Beszel agent is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'beszel-agent'
  url64bit       = 'https://github.com/henrygd/beszel/releases/download/v0.21.2/beszel-agent_windows_amd64.zip'
  checksum64     = '34fd3ee015009fb511eb32c155082b03f76c50da71ca9a7daed161925894e0e0'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
