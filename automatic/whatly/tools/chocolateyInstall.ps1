$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'whatly'
  fileType       = 'msi'
  url64bit       = 'https://github.com/shakaran/whatly/releases/download/v7.9.3/whatly-7.9.3-x64.msi'
  checksum64     = 'f30b0c38b87c4524209231aa802b64a0d03198e219561b334e3bae8f8e19b683'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$($env:TEMP)\$($env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Whatly*'
}

Install-ChocolateyPackage @packageArgs
