$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'cadzinho'
  fileType       = 'msi'
  url            = 'https://github.com/zecruel/CadZinho/releases/download/0.6.0/cadzinho.msi'
  checksum       = 'ef540a6abbadb26a64917e05948eae8580c98f5564ff79ef2ec3ee75f3483e13'
  checksumType   = 'sha256'
  silentArgs     = "/qn /norestart ALLUSERS=1 /l*v `"$($env:TEMP)\$($env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'CadZinho*'
}

Install-ChocolateyPackage @packageArgs
