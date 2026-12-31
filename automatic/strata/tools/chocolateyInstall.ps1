$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Strata is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'strata'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Niko1221/Strata/releases/download/v0.2.48/Strata-0.2.48-windows-x64-setup.exe'
  checksum64     = '9ba8e7f79a79873f4234e11c6a356dc2ef95a64e64ca4ade9224818322c34d99'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Strata'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.2.48' -and -not $env:ChocolateyForce) {
  Write-Host "Strata $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
