$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'pulsesms'
  fileType       = 'exe'
  url            = 'https://github.com/maplemedia/pulse-sms-desktop/releases/download/v4.5.4/pulse-sms-4.5.4-ia32.exe'
  checksum       = '7f84233d26b1835068796396ecd366d2baf9ce5189d6ea896f2733b12f3c4578'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/maplemedia/pulse-sms-desktop/releases/download/v4.5.4/pulse-sms-4.5.4-x64.exe'
  checksum64     = 'b068ef4c6cc93f031976807824dbc3bf78f11fdecddc62ff20352946cf81b4a6'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Pulse SMS*'
}

Install-ChocolateyPackage @packageArgs
