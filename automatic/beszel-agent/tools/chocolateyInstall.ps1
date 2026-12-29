$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'The Beszel agent is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'beszel-agent'
  url64bit       = 'https://github.com/henrygd/beszel/releases/download/v0.22.0/beszel-agent_windows_amd64.zip'
  checksum64     = '1daf87c1caaeda2aa922fe4f1a11b8dd13386e851b59e8be017fc3039af13a64'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
