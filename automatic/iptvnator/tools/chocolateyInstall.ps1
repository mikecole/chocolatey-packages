$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'IPTVnator is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'iptvnator'
  fileType       = 'exe'
  url64bit       = 'https://github.com/4gray/iptvnator/releases/download/v0.26.0/iptvnator-0.26.0-windows-x64-setup.exe'
  checksum64     = '01b16eded1e4d24123ea043cbe084386336e10c3ddf2253baf948aab6e221f18'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'IPTVnator*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+' } | ForEach-Object { [version] ($_.DisplayVersion -replace '-', '.') } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.26.0' -and -not $env:ChocolateyForce) {
  Write-Host "IPTVnator $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
