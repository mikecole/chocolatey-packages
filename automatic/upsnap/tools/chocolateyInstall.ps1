$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'UpSnap is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'upsnap'
  url64bit       = 'https://github.com/seriousm4x/UpSnap/releases/download/5.7.7/UpSnap_5.7.7_windows_amd64.zip'
  checksum64     = '1abd60e3450ba6d59f1cf4c48d32505370d208453e3d8b0514a625b25900726a'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# The command is upsnap.cmd
Set-Content -LiteralPath (Join-Path $tools 'upsnap.exe.ignore') -Value '' -Encoding Ascii

Install-BinFile -Name 'upsnap' -Path (Join-Path $tools 'upsnap.cmd')
