$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Clash Nyanpasu for 64-bit Windows only.' }

$packageArgs = @{
  packageName    = 'clash-nyanpasu'
  fileType       = 'exe'
  url64bit       = 'https://github.com/libnyanpasu/clash-nyanpasu/releases/download/v2.0.1/Clash.Nyanpasu_2.0.1_x64-setup.exe'
  checksum64     = 'c0614aa0df4749068bf8fc9a9d3fcd3e8632843af454a8b649c47f2b38797a41'
  checksumType64 = 'sha256'
  silentArgs     = '/S /AllUsers'
  validExitCodes = @(0)
  softwareName   = 'Clash Nyanpasu*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.0.1' -and -not $env:ChocolateyForce) {
  Write-Host "Clash Nyanpasu $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/AllUsers', '/CurrentUser' }

# The installer closes the app. /R starts it again, because Windows can depend on its proxy.
if (Get-Process -Name 'Clash Nyanpasu', 'clash-nyanpasu' -ErrorAction SilentlyContinue) { $packageArgs.silentArgs += ' /R' }

Install-ChocolateyPackage @packageArgs
