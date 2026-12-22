$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'shutterencoder'
  fileType       = 'exe'
  url64bit       = 'https://www.shutterencoder.com/Shutter%20Encoder%2020.6%20Windows%2064bits.exe'
  checksum64     = 'd895110779cbe5aa386e839094b00eaa9a435c7bfed7b457c448b8fcff2ccd18'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Shutter Encoder*'
}

Install-ChocolateyPackage @packageArgs
