$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'whatly'
  fileType       = 'msi'
  url64bit       = 'https://github.com/shakaran/whatly/releases/download/v7.8.0/whatly-7.8.0-x64.msi'
  checksum64     = '602bfe81017b08432324fa0d5583276e26e727d45866444ec8e2b6df3e57209b'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$($env:TEMP)\$($env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Whatly*'
}

Install-ChocolateyPackage @packageArgs
