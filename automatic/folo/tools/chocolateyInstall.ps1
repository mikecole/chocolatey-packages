$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Folo is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'folo'
  fileType       = 'exe'
  url64bit       = 'https://github.com/RSSNext/Folo/releases/download/desktop%2Fv1.19.0/Folo-1.19.0-windows-x64.exe'
  checksum64     = '5f17bacaba296f74dc39d44109cd88c4f5eff989499087a3d3a21a22ff5a0916'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'Folo'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.19.0' -and -not $env:ChocolateyForce) {
  Write-Host "Folo $installed is already installed."
  return
}

# The installer can't replace files that are in use
$folder = Join-Path $env:LOCALAPPDATA 'Folo'
$running = Get-Process Folo -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Folo.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
