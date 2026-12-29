$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jump-desktop'
  fileType       = 'exe'
  url            = 'https://mirror.jumpdesktop.com/downloads/viewer/JumpDesktop.exe'
  checksum       = '8675d4e36ea3a38719a762dfce8d7debf69eb629d70c350bb91c272d3719e787'
  checksumType   = 'sha256'
  silentArgs     = "/exenoui /exenoupdates /qn /norestart /l*v `"$env:TEMP\jump-desktop.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Jump Desktop'
}

Install-ChocolateyPackage @packageArgs
