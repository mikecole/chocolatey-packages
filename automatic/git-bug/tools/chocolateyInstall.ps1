$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'git-bug is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'git-bug'
  url64bit       = 'https://github.com/git-bug/git-bug/releases/download/v0.12.0/git-bug_windows_amd64.zip'
  checksum64     = '97e4740c3a845d78683625a4c52dc7ee3d2cb63853f3ec489be5c03343a559c3'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
