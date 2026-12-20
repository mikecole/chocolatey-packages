$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'friction'
  fileType       = 'exe'
  url64bit       = 'https://github.com/friction2d/friction/releases/download/v1.0.0/friction-1.0.0-setup-win64.exe'
  checksum64     = '73aaba5a9681d829bf6b06699b1d509902fe5f39890e4c56d681f210f70a271f'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS'
  validExitCodes = @(0)
  softwareName   = 'Friction*'
}

Install-ChocolateyPackage @packageArgs
