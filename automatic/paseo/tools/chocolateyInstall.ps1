$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Paseo is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'paseo'
  fileType       = 'exe'
  url64bit       = 'https://github.com/getpaseo/paseo/releases/download/v0.23.0/Paseo-Setup-0.23.0-x64.exe'
  checksum64     = '401acb1f269a39b43b19376113b0ab3e72eaf97cf2e3a36d462973f6a852cb47'
  checksumType64 = 'sha256'
  silentArgs     = '/currentuser /S'
  validExitCodes = @(0)
  softwareName   = 'Paseo*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.23.0' -and -not $env:ChocolateyForce) {
  Write-Host "Paseo $installed is already installed."
  return
}

# The app starts a second program in the background, which would keep its files in use
$running = Get-Process Paseo -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Programs\*" }
if ($running) {
  Write-Warning 'Closing Paseo.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
