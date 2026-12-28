$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'leanfps'
  fileType       = 'exe'
  url64bit       = 'https://dl.leanfps.com/windows/0.7.0/LeanFPS-Setup-0.7.0.exe'
  checksum64     = 'ffb592d3900bc04f3914615368204e3864c53b4c2073f7914582e09649dae4c3'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'LeanFPS'
}

Install-ChocolateyPackage @packageArgs
