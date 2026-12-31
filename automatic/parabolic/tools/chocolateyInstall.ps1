$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Parabolic is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'parabolic'
  fileType       = 'exe'
  url64bit       = 'https://github.com/NickvisionApps/Parabolic/releases/download/2026.5.0/NickvisionParabolicSetup.exe'
  checksum64     = '6e87c1e811ad9b6dcb72dfe7acb4f8487312f9064695f3da031d358c11055225'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'Nickvision Parabolic*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2026.5.0' -and -not $env:ChocolateyForce) {
  Write-Host "Parabolic $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process Nickvision.Parabolic.WinUI -ErrorAction SilentlyContinue
if ($running) {
  Write-Warning 'Closing Parabolic.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
