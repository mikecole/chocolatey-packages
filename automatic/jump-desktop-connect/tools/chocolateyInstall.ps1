$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jump-desktop-connect'
  fileType       = 'exe'
  url            = 'https://mirror.jumpdesktop.com/downloads/connect/JumpDesktopConnect.exe'
  checksum       = '7afbbff92b8b3cadb5928984fdaf79618353abf56a0bab62d02179e4fd973b5b'
  checksumType   = 'sha256'
  silentArgs     = "/exenoui /exenoupdates /qn /norestart /l*v `"$env:TEMP\jump-desktop-connect.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Jump Desktop Connect'
}

Install-ChocolateyPackage @packageArgs
