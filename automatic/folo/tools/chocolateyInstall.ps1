$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Folo is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'folo'
  fileType       = 'exe'
  url64bit       = 'https://github.com/RSSNext/Folo/releases/download/desktop/v1.20.0/Folo-1.20.0-windows-x64.exe'
  checksum64     = '7f690e48fba03a00c23673b0c896168f33352e0bbf7b928cd0d2dcdd72458385'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'Folo'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.20.0' -and -not $env:ChocolateyForce) {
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
