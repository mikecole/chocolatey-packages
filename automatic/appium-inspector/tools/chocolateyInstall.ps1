$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Appium Inspector is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'appium-inspector'
  fileType       = 'exe'
  url64bit       = 'https://github.com/appium/appium-inspector/releases/download/v2026.12.1/Appium-Inspector-2026.12.1-win-x64.exe'
  checksum64     = '80576d0ecb5bcea698bb8334fa84ea3f93f8aae4e120ebc27c23cbc071cb189c'
  checksumType64 = 'sha256'
  silentArgs     = '/S /allusers'
  validExitCodes = @(0)
  softwareName   = 'Appium Inspector *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2026.12.1' -and -not $env:ChocolateyForce) {
  Write-Host "Appium Inspector $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

Install-ChocolateyPackage @packageArgs
