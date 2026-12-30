$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'OpenChamber is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'openchamber'
  fileType       = 'exe'
  url64bit       = 'https://github.com/openchamber/openchamber/releases/download/v2.12.1/OpenChamber-2.12.1-win-x64.exe'
  checksum64     = '681b6fb9229e38db0b5e42e38cf123e9a706377926cb2e69fc7f89ec171ec200'
  checksumType64 = 'sha256'
  silentArgs     = '/currentuser /S'
  validExitCodes = @(0)
  softwareName   = 'OpenChamber *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.12.1' -and -not $env:ChocolateyForce) {
  Write-Host "OpenChamber $installed is already installed."
  return
}

# The app has several programs that keep running in the background, which would keep its files in use
$running = Get-Process Open* -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Programs\*OpenChamber*" -or $_.Path -like "$env:LOCALAPPDATA\Programs\@openchamber*" }
if ($running) {
  Write-Warning 'Closing OpenChamber.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
