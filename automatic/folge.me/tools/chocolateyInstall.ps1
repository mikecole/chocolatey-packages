$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'folge.me'
  fileType       = 'exe'
  url64bit       = 'https://cdn.folge.me/Folge-2.0.0-52f23.exe'
  checksum64     = '9420679b90ad7dd691b7069bd72fb559153f98b9f7cf0a3db2869f623ab3410c'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'Folge*'
}

Install-ChocolateyPackage @packageArgs
