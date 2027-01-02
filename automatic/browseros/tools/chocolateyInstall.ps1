$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has BrowserOS for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'browseros'
  fileType       = 'exe'
  url64bit       = 'https://github.com/browseros-ai/BrowserOS/releases/download/v0.51.0/BrowserOS_v0.51.0_x64_installer.exe'
  checksum64     = '080e2ab5380b339ee89d992c53fa40bf22ab422da14f47328321c091169f9b92'
  checksumType64 = 'sha256'
  # For all users, and without starting it
  silentArgs     = '--system-level --do-not-launch-chrome'
  validExitCodes = @(0)
  softwareName   = 'BrowserOS'
}

# 4 means that a newer version is installed already, because the browser can update itself
$packageArgs.validExitCodes = @(0, 4)
Install-ChocolateyPackage @packageArgs
