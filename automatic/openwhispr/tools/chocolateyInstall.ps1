$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'OpenWhispr is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'openwhispr'
  fileType       = 'exe'
  url64bit       = 'https://github.com/OpenWhispr/openwhispr/releases/download/v1.12.8/OpenWhispr-Setup-1.12.8.exe'
  checksum64     = '43d1b4b58731a2d8c85539f7bb1256ff979b9b6148c7c86a1b1ff40214b08987'
  checksumType64 = 'sha256'
  silentArgs     = '/S /allusers'
  validExitCodes = @(0)
  softwareName   = 'OpenWhispr *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.12.8' -and -not $env:ChocolateyForce) {
  Write-Host "OpenWhispr $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

Install-ChocolateyPackage @packageArgs
