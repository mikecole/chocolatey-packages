$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'lz4'
  url            = 'https://github.com/lz4/lz4/releases/download/v1.12.0/lz4_win32_v1_12_0.zip'
  checksum       = '33d4361469b34917787e508e72c8687eb0317c6c998d96e65e278209dac629a1'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/lz4/lz4/releases/download/v1.12.0/lz4_win64_v1_12_0.zip'
  checksum64     = 'afd1c07c5ee0affedcd5b5e91f77b896797daaaac259480205bdbb7199179496'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
