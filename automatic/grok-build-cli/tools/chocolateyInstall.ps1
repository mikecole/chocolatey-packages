$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Grok Build is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'grok-build-cli'
  fileFullPath   = Join-Path $tools 'grok.exe'
  url64bit       = 'https://x.ai/cli/grok-1.0.122-windows-x86_64.exe'
  checksum64     = '6f6a4f4ecf60f426ebfdc92591b5dbdcb252430b3a52455b986bcfdc29b58d93'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
