$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has ext4-win-driver for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'ext4-win-driver'
  fileType       = 'msi'
  url64bit       = 'https://github.com/antimatter-studios/ext4-win-driver/releases/download/v0.3.2/ext4-win-driver-0.3.2-x64.msi'
  checksum64     = '054186d3142add3f932bf44bc65241c2604002d7041fb3b48097f78a3184f03f'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\ext4-win-driver.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'ext4-win-driver*'
}

Install-ChocolateyPackage @packageArgs
