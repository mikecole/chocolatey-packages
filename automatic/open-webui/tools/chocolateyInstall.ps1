$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Open WebUI is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'open-webui'
  fileType       = 'exe'
  url64bit       = 'https://github.com/open-webui/desktop/releases/download/v0.1.4/open-webui-x64-setup.exe'
  checksum64     = 'a5bfe726d1eb84de87e3d093d8e3db6bccc385545a07b755c9ac4efa28131e5c'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Open WebUI*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.1.4' -and -not $env:ChocolateyForce) {
  Write-Host "Open WebUI $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
