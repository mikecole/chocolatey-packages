$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Readest is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'readest'
  fileType       = 'exe'
  url64bit       = 'https://github.com/readest/readest/releases/download/v0.12.26/Readest_0.12.26_x64-setup.exe'
  checksum64     = '589808032b97b8fac7107adbf69d02476d361df220baabd410d530b854aebdb8'
  checksumType64 = 'sha256'
  silentArgs     = '/AllUsers /S'
  validExitCodes = @(0)
  softwareName   = 'Readest'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.12.26' -and -not $env:ChocolateyForce) {
  Write-Host "Readest $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/AllUsers', '/CurrentUser' }

Install-ChocolateyPackage @packageArgs
