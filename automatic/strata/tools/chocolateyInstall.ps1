$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Strata is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'strata'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Niko1221/Strata/releases/download/v0.2.47/Strata-0.2.47-windows-x64-setup.exe'
  checksum64     = '891f45936b9385da8c0d18b0ad8a7a1d9bdfe874ebc64cc385fd736949e22d26'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Strata'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '0.2.47' -and -not $env:ChocolateyForce) {
  Write-Host "Strata $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
