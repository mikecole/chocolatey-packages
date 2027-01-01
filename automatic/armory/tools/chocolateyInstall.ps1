$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Armory is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'armory'
  fileType       = 'exe'
  url64bit       = 'https://github.com/goatpig/BitcoinArmory/releases/download/v0.96.5/armory_0.96.5_win64.exe'
  checksum64     = '47dcd88e5fbbe8983504bbd70e32121d5a0686fe496ba72770e5f44ca3a063d5'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Bitcoin Armory*'
}

Install-ChocolateyPackage @packageArgs
