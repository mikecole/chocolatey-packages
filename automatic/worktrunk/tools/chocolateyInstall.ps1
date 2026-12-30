$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Worktrunk is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'worktrunk'
  url64bit       = 'https://github.com/max-sixty/worktrunk/releases/download/v0.86.0/worktrunk-x86_64-pc-windows-msvc.zip'
  checksum64     = '4bf8be329a6d61b73f2b35c90f13d0fee8628772293d9ffd64203d25e992799d'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# "wt" is the command of Windows Terminal, so offer only git-wt, like the winget package
New-Item -ItemType File -Path (Join-Path $tools 'wt.exe.ignore') -Force | Out-Null
