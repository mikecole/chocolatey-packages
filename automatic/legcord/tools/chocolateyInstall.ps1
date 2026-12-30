$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Legcord is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'legcord'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Legcord/Legcord/releases/download/v1.3.1/Legcord-1.3.1-win-x64.exe'
  checksum64     = '11cba42177d200a8919f0cc0f0faee39574a062f5e01f5b3d28748d14d327245'
  checksumType64 = 'sha256'
  silentArgs     = '/S /allusers'
  validExitCodes = @(0)
  softwareName   = 'Legcord *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.3.1' -and -not $env:ChocolateyForce) {
  Write-Host "Legcord $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

Install-ChocolateyPackage @packageArgs
