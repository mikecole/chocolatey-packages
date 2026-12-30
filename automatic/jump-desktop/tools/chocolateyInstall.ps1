$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jump-desktop'
  fileType       = 'exe'
  url            = 'https://mirror.jumpdesktop.com/downloads/viewer/JumpDesktop.exe'
  checksum       = 'b18b06f1500711c180e6406d87d2e16ed50100fd794f185dbac406b83055b43b'
  checksumType   = 'sha256'
  silentArgs     = "/exenoui /exenoupdates /qn /norestart /l*v `"$env:TEMP\jump-desktop.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Jump Desktop'
}

Install-ChocolateyPackage @packageArgs
