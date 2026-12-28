$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'electerm is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'electerm'
  fileType       = 'exe'
  url64bit       = 'https://github.com/electerm/electerm/releases/download/v6.8.6/electerm-6.8.6-win-x64-installer.exe'
  checksum64     = '5565e3cce776fefc3a54f01acd400c26a3ba093b71f22d97d8b8190c7e981c01'
  checksumType64 = 'sha256'
  silentArgs     = '/S /allusers'
  validExitCodes = @(0)
  softwareName   = 'electerm *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '6.8.6' -and -not $env:ChocolateyForce) {
  Write-Host "electerm $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

Install-ChocolateyPackage @packageArgs
