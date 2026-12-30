$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Pueue is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The command
$packageArgs = @{
  packageName    = 'pueue'
  fileFullPath   = Join-Path $tools 'pueue.exe'
  url64bit       = 'https://github.com/Nukesor/pueue/releases/download/v4.0.5/pueue-x86_64-pc-windows-msvc.exe'
  checksum64     = '398cc179b732724bb901791b6ecc2938ac36be8fd408291299e832b7d43c80ee' # command
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# The background program
$daemonArgs = @{
  packageName    = 'pueue'
  fileFullPath   = Join-Path $tools 'pueued.exe'
  url64bit       = 'https://github.com/Nukesor/pueue/releases/download/v4.0.5/pueued-x86_64-pc-windows-msvc.exe'
  checksum64     = '047a0dbe0148de8fcb6ec18c503a3709b466e80ac8449f14955290f5e8196937' # daemon
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @daemonArgs
