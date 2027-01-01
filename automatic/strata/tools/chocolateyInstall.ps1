$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Strata is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'strata'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Niko1221/Strata/releases/download/v0.2.49/Strata-0.2.49-windows-x64-setup.exe'
  checksum64     = '19c8c3054ab28106575f43bf5feb0d624951af73b8910d5471b7668553c056d5'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Strata'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.2.49' -and -not $env:ChocolateyForce) {
  Write-Host "Strata $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
