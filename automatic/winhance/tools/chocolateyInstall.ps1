$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Winhance is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'winhance'
  fileType       = 'exe'
  url64bit       = 'https://github.com/memstechtips/Winhance/releases/download/v26.12.20/Winhance.Installer.exe'
  checksum64     = '1007332698ca26afb558cf424a7c9fdb1a63acab7b75803a96ff315789d4c2e6'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /ALLUSERS'
  validExitCodes = @(0)
  softwareName   = 'Winhance*'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '26.12.20' -and -not $env:ChocolateyForce) {
  Write-Host "Winhance $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
