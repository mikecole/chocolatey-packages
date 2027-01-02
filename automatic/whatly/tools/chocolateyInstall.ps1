$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'whatly'
  fileType       = 'msi'
  url64bit       = 'https://github.com/shakaran/whatly/releases/download/v7.9.4/whatly-7.9.4-x64.msi'
  checksum64     = 'd928a0fd9953773cf0dc7a14136adf795336df34874e0508b2ea2858cf02916e'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$($env:TEMP)\$($env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Whatly*'
}

Install-ChocolateyPackage @packageArgs
