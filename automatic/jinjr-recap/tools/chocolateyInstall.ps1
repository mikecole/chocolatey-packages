$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jinjr-recap'
  fileType       = 'exe'
  url64bit       = 'https://github.com/ItsRealDennis/jinjr-recap/releases/download/v1.2.0/JinjrRecap-Setup-1.2.0.exe'
  checksum64     = '1d490062c2ec19affac326a5c3bc204c8dd32f622fc5eea4d102a9a4d79692b6'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Jinjr Recap*'
}

Install-ChocolateyPackage @packageArgs
