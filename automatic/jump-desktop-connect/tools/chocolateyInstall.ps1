$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jump-desktop-connect'
  fileType       = 'exe'
  url            = 'https://mirror.jumpdesktop.com/downloads/connect/JumpDesktopConnect.exe'
  checksum       = '9a8517cdad0da0caaaaf077b828b4e689f56ead8556f1b059e25ff950d44d0b5'
  checksumType   = 'sha256'
  silentArgs     = "/exenoui /exenoupdates /qn /norestart /l*v `"$env:TEMP\jump-desktop-connect.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Jump Desktop Connect'
}

Install-ChocolateyPackage @packageArgs
