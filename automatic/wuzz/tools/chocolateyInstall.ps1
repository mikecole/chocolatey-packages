$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has wuzz for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'wuzz'
  fileFullPath   = Join-Path $tools 'wuzz.exe'
  url64bit       = 'https://github.com/asciimoo/wuzz/releases/download/v0.5.0/wuzz_windows_amd64.exe'
  checksum64     = 'c23d9fa911eef513d7cdda239f3c79bed0a263d4c206250786aa8e00983691bd'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
