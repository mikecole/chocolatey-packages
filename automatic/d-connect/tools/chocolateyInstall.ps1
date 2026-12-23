$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'd-connect'
  fileType       = 'exe'
  url64bit       = 'https://github.com/DharunAnandan/D-Connect/releases/download/v1.0.5/D-Connect-1.0.5-windows-setup.exe'
  checksum64     = 'e1f7582669b3089a6a9ad4d5dd26572a4059ff76cab1afe613794d6258fcb7fb'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'D-Connect*'
}

Install-ChocolateyPackage @packageArgs
