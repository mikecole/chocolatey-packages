$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Mendix Studio Pro is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'mendix-studio-pro'
  fileType       = 'exe'
  url64bit       = 'https://artifacts.rnd.mendix.com/modelers/Mendix-11.18.0-Setup.exe'
  checksum64     = '0509839f156a66fd911d179eb3455330fd6ebe7bef8722bff47c1a3d840100fa'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010)
  softwareName   = 'Mendix*'
}

Install-ChocolateyPackage @packageArgs
