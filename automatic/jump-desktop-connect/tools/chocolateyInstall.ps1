$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jump-desktop-connect'
  fileType       = 'exe'
  url            = 'https://mirror.jumpdesktop.com/downloads/connect/JumpDesktopConnect.exe'
  checksum       = '54c343e5fc2322b1179cc971e7473472a695ef01370614bf970de96460a9d120'
  checksumType   = 'sha256'
  silentArgs     = "/exenoui /exenoupdates /qn /norestart /l*v `"$env:TEMP\jump-desktop-connect.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Jump Desktop Connect'
}

Install-ChocolateyPackage @packageArgs
