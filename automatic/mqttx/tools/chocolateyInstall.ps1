$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'MQTTX is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'mqttx'
  fileType       = 'exe'
  url64bit       = 'https://github.com/emqx/MQTTX/releases/download/v1.14.1/MQTTX-Setup-1.14.1-x64.exe'
  checksum64     = '7e9ce6c8e6f3cc3eebfce05bcc4b505286bd3a983e8853050ccf4f326fa6bfaa'
  checksumType64 = 'sha256'
  silentArgs     = '/S /allusers'
  validExitCodes = @(0)
  softwareName   = 'MQTTX *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.14.1' -and -not $env:ChocolateyForce) {
  Write-Host "MQTTX $installed is already installed."
  return
}

# Update a copy that is installed for the current user only where it is, instead of adding a second one
if ($keys | Where-Object { $_.PSPath -match 'HKEY_CURRENT_USER' }) { $packageArgs.silentArgs = $packageArgs.silentArgs -replace '/allusers', '/currentuser' }

Install-ChocolateyPackage @packageArgs
