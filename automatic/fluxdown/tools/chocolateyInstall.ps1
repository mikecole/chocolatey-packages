$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'FluxDown is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'fluxdown'
  fileType       = 'exe'
  url64bit       = 'https://github.com/zerx-lab/FluxDown/releases/download/v0.6.14/FluxDown-0.6.14-windows-x64-setup.exe'
  checksum64     = '8fdcb71bd14092060a7cb84debbf5f42b449b2d2fd8be4948371fe4e6708c913'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /CURRENTUSER'
  validExitCodes = @(0)
  softwareName   = 'FluxDown*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.6.14' -and -not $env:ChocolateyForce) {
  Write-Host "FluxDown $installed is already installed."
  return
}

# The installer can't replace files that are in use
$running = Get-Process | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Programs\FluxDown\*" }
if ($running) {
  Write-Warning 'Closing FluxDown.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Install-ChocolateyPackage @packageArgs

# The installer opens the app, also in a silent install. Close it again, unless it was open before
if (-not $running) {
  for ($i = 0; $i -lt 10; $i++) {
    Start-Sleep -Seconds 1
    Get-Process | Where-Object { $_.Path -like "$env:LOCALAPPDATA\Programs\FluxDown\*" } | Stop-Process -Force -ErrorAction SilentlyContinue
  }
}
