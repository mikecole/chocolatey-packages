$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'mactype'
  fileType       = 'exe'
  url            = 'https://github.com/snowie2000/mactype/releases/download/v1.2025.6.9/MacTypeInstaller_2025.6.9.exe'
  checksum       = '66678f5535c2e2aa24d20d538612cf340acf9113b63579f722404e4ece9dd0de'
  checksumType   = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'MacType*'
}

Install-ChocolateyPackage @packageArgs
