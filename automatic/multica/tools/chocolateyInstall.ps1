$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Multica is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'multica'
  fileType       = 'exe'
  url64bit       = 'https://github.com/multica-ai/multica/releases/download/v0.19.1/multica-desktop-0.19.1-windows-x64.exe'
  checksum64     = 'eb5169eb79cd2ff25f720f9044ac6f24f75b6c6d1868cf7216b4ad1017b40f4b'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Multica*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.19.1' -and -not $env:ChocolateyForce) {
  Write-Host "Multica $installed is already installed."
  return
}

# The app starts a second program in the background, which would keep its files in use
$running = Get-Process Multica -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Programs\*" }
if ($running) {
  Write-Warning 'Closing Multica.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs
