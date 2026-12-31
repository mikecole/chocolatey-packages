$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Rayburst is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'rayburst'
  fileType       = 'exe'
  url64bit       = 'https://github.com/AnInsomniacy/rayburst/releases/download/v4.1.4/Rayburst_4.1.4_x64-setup.exe'
  checksum64     = '2d9fb8b4f878924ee98939afbbb3e5741b698c6c36dd1ee0fd617cc1481748d5'
  checksumType64 = 'sha256'
  silentArgs     = '/S /AllUsers'
  validExitCodes = @(0)
  softwareName   = 'Rayburst'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '4.1.4' -and -not $env:ChocolateyForce) {
  Write-Host "Rayburst $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/AllUsers', '/CurrentUser' }

Install-ChocolateyPackage @packageArgs
