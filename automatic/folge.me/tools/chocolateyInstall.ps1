$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'folge.me'
  fileType       = 'exe'
  url64bit       = 'https://cdn.folge.me/Folge-1.42.0.exe'
  checksum64     = 'b86a73b878bc5b702bc51d068ab63d1b3518905798c8bf33a3a2b5a8c6d5358b'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'Folge*'
}

Install-ChocolateyPackage @packageArgs
