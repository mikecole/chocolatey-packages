$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'leanfps'
  fileType       = 'exe'
  url64bit       = 'https://dl.leanfps.com/windows/0.6.0/LeanFPS-Setup-0.6.0.exe'
  checksum64     = 'b0df787a458b2f3ab8da02194f3865487496d2ac3f131f06076256d122e87f17'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'LeanFPS'
}

Install-ChocolateyPackage @packageArgs
