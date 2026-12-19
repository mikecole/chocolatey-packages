$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'meinberg-ntp'
  fileType       = 'exe'
  url            = 'https://www.meinbergglobal.com/download/ntp/windows/ntp-4.2.8p18a2-win32-setup.exe'
  checksum       = 'f933bc66ed987eb436f8345f6331de4ffad24e6ce5e5a6f5ce98109b7b29f164'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Network Time Protocol*'
}

Install-ChocolateyPackage @packageArgs
