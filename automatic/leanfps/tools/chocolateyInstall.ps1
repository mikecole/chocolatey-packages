$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'leanfps'
  fileType       = 'exe'
  url64bit       = 'https://dl.leanfps.com/windows/0.5.0/LeanFPS-Setup-0.5.0.exe'
  checksum64     = '27f48098cca673d60d723fa5c849068c738da74e7a2eef561c8c0d23f9b8eecd'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'LeanFPS'
}

Install-ChocolateyPackage @packageArgs
