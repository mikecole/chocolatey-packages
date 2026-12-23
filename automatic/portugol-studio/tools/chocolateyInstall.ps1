$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'portugol-studio'
  fileType       = 'exe'
  # One 32-bit installer, for both 32- and 64-bit Windows
  url            = 'https://github.com/UNIVALI-LITE/Portugol-Studio/releases/download/v2.7.5/portugol-studio-2.7.5-windows.exe'
  checksum       = 'd8aa3364c59d2a6693e9eecd890368e7c2f6096c60b1dd9ff52f50f67efdd7e3'
  checksumType   = 'sha256'
  silentArgs     = '--mode unattended'
  validExitCodes = @(0)
  softwareName   = 'Portugol Studio*'
}

Install-ChocolateyPackage @packageArgs
