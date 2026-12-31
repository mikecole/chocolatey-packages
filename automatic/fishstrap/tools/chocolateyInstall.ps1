$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Fishstrap is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'fishstrap'
  fileType       = 'exe'
  url64bit       = 'https://github.com/fishstrap/fishstrap/releases/download/v3.3.1/Fishstrap.exe'
  checksum64     = 'b39efeff2d61c2ed1471a9d1c78687248179d00d444247cd392075282e4fe327'
  checksumType64 = 'sha256'
  silentArgs     = '-quiet'
  validExitCodes = @(0)
  softwareName   = 'Fishstrap'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '3.3.1' -and -not $env:ChocolateyForce) {
  Write-Host "Fishstrap $installed is already installed."
  return
}

# Over an older version, it needs -upgrade as well. Otherwise it asks whether to replace it.
if ($keys) { $packageArgs.silentArgs = '-upgrade -quiet' }

# It can't replace a running copy
$running = Get-Process Fishstrap -ErrorAction SilentlyContinue
if ($running) {
  Write-Warning 'Closing Fishstrap.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
