$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'gai'
  fileType       = 'exe'
  url64bit       = 'https://webpath.iche2.com/release/Gai-1.3.1-Setup.exe'
  checksum64     = '56440aae787409b48436f104a3f6b1c6a9ae0a04b7208f98dfa708d1fdedfc07'
  checksumType64 = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS /LOG=`"$env:TEMP\gai.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Gai*'
}

Install-ChocolateyPackage @packageArgs
