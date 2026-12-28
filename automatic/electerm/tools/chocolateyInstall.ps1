$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'electerm is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'electerm'
  fileType       = 'exe'
  url64bit       = 'https://github.com/electerm/electerm/releases/download/v7.0.6/electerm-7.0.6-win-x64-installer.exe'
  checksum64     = 'c3ee733069e67914ee4cff22777b76e4c7c4c8f823bb44d8839d1c70af6efce1'
  checksumType64 = 'sha256'
  silentArgs     = '/S /allusers'
  validExitCodes = @(0)
  softwareName   = 'electerm *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '7.0.6' -and -not $env:ChocolateyForce) {
  Write-Host "electerm $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

Install-ChocolateyPackage @packageArgs
