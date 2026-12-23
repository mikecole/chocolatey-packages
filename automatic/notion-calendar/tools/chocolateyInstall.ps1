$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'notion-calendar'
  fileType       = 'exe'
  url64bit       = 'https://calendar-desktop-release.notion-static.com/Notion%20Calendar%20Setup%201.144.0.exe'
  checksum64     = '98c60fc45e63242d988d05cee63f856f45e17cddb91370ca40526778acbfcd82'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Notion Calendar*'
}

Install-ChocolateyPackage @packageArgs
