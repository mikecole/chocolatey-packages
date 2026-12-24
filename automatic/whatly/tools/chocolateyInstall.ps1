$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'whatly'
  fileType       = 'msi'
  url64bit       = 'https://github.com/shakaran/whatly/releases/download/v7.9.2/whatly-7.9.2-x64.msi'
  checksum64     = 'eac60d3b2411f73d7ec089da14cb7690750505babcd3bf2e8c08123b8b8c3ff5'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$($env:TEMP)\$($env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Whatly*'
}

Install-ChocolateyPackage @packageArgs
