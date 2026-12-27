$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'leanfps'
  fileType       = 'exe'
  url64bit       = 'https://dl.leanfps.com/windows/0.5.1/LeanFPS-Setup-0.5.1.exe'
  checksum64     = '05910de3b24e8aa5d5b8e804ddedb81c808431dc366ce31e4d7a83b015eba82a'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'LeanFPS'
}

Install-ChocolateyPackage @packageArgs
