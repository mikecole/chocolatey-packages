$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Audiveris is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'audiveris'
  fileType       = 'msi'
  url64bit       = 'https://github.com/Audiveris/audiveris/releases/download/5.11.0/Audiveris-5.11.0-windows-x86_64.msi'
  checksum64     = 'ac221b0d39a90e32b7f43dbf9f5d5a45ff8b5424076af21b65278955688dac71'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\audiveris.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Audiveris*'
}

Install-ChocolateyPackage @packageArgs
