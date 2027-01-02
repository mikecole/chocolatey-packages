$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Parallels Client for 64-bit Windows only.' }
if ('ARM64' -in $env:PROCESSOR_ARCHITECTURE, $env:PROCESSOR_ARCHITEW6432) { throw 'This package has Parallels Client for Intel and AMD processors only, not for ARM.' }

$packageArgs = @{
  packageName    = 'parallels-client'
  fileType       = 'msi'
  url64bit       = 'https://download.parallels.com/ras/v22/22.0.1.28280/RASClient-x64-22.0.28280.msi'
  checksum64     = '6c9a70a95d9324e88623763bf2baab7937ff77b9de2183d7113e377057dd3dc2'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\parallels-client.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Parallels Client*'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '22.0.28280' -and -not $env:ChocolateyForce) {
  Write-Host "Parallels Client $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
