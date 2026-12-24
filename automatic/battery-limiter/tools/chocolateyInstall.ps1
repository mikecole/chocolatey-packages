$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$zipArgs = @{
  packageName   = 'battery-limiter'
  unzipLocation = $toolsDir
  url           = 'https://www.robotonfire.com/bl/download/setup.zip'
  checksum      = 'da158ee05111d8a5af2ebc1446afc592d44efc5755ae52995700acaa240644bd'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @zipArgs

$packageArgs = @{
  packageName    = 'battery-limiter'
  fileType       = 'msi'
  file           = Join-Path $toolsDir 'BLSetup.msi'
  # ALLUSERS=1: it would otherwise install for the current user only
  silentArgs     = "ALLUSERS=1 /qn /norestart /l*v `"$env:TEMP\battery-limiter.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Battery Limiter'
}

Install-ChocolateyInstallPackage @packageArgs

Remove-Item "$toolsDir\BLSetup.msi", "$toolsDir\setup.exe" -Force -ErrorAction SilentlyContinue
if (Test-Path "$toolsDir\setup.exe") { New-Item "$toolsDir\setup.exe.ignore" -Type File -Force | Out-Null }
