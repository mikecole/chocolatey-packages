$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'gai'
  fileType       = 'exe'
  url64bit       = 'https://webpath.iche2.com/release/Gai-1.3.0-Setup.exe'
  checksum64     = 'e1470c5e9bd01a840885d19a7393d44978437c03249fb701cecbcc9499b024c6'
  checksumType64 = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS /LOG=`"$env:TEMP\gai.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Gai*'
}

Install-ChocolateyPackage @packageArgs
