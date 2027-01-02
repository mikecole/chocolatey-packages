$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Saber for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'saber'
  fileType       = 'exe'
  url64bit       = 'https://github.com/saber-notes/saber/releases/download/v1.38.0/SaberInstaller_v1.38.0.exe'
  checksum64     = 'd15000d040f585c967821deaea4701879923edae191bd0a9a8e6a18ed753492a'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS'
  validExitCodes = @(0)
  softwareName   = 'Saber*'
}

# The app can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] $Matches[0] } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.38.0' -and -not $env:ChocolateyForce) {
  Write-Host "Saber $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
