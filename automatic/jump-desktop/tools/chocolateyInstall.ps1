$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jump-desktop'
  fileType       = 'exe'
  url            = 'https://mirror.jumpdesktop.com/downloads/viewer/JumpDesktop.exe'
  checksum       = '1012a6425f893d12928ac375a11adf0efbe5308f225430d555c7a66b831a3ade'
  checksumType   = 'sha256'
  silentArgs     = "/exenoui /exenoupdates /qn /norestart /l*v `"$env:TEMP\jump-desktop.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Jump Desktop'
}

Install-ChocolateyPackage @packageArgs
