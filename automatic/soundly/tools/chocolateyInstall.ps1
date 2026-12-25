$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'soundly'
  fileType       = 'exe'
  url            = 'https://storage.googleapis.com/soundlyapp/soundly-setup.exe'
  checksum       = '87da17125635fe68cafbc82870069f9e0db39a53164968423a66d5ef69889e4b'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Soundly*'
}

Install-ChocolateyPackage @packageArgs
