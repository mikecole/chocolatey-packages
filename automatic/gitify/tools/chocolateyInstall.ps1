$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Gitify is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'gitify'
  fileType       = 'exe'
  url64bit       = 'https://github.com/gitify-app/gitify/releases/download/v8.4.0/Gitify-Setup-8.4.0.exe'
  checksum64     = 'c1030eff0598f0a99c704bfd9fe7536e42a5714e33f61687e4a95bb533ffb853'
  checksumType64 = 'sha256'
  silentArgs     = '/S /allusers'
  validExitCodes = @(0)
  softwareName   = 'Gitify*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '8.4.0' -and -not $env:ChocolateyForce) {
  Write-Host "Gitify $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

Install-ChocolateyPackage @packageArgs
