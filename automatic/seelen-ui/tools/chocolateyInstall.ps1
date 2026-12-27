$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Seelen UI is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'seelen-ui'
  fileType       = 'exe'
  url64bit       = 'https://github.com/eythaann/Seelen-UI/releases/download/v2.9.0/Seelen.UI_2.9.0_x64-setup.exe'
  checksum64     = '64a190d7be44426a95b900c524a15d71044957160a245300c9ee98e2ad2be906'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Seelen UI'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.9.0' -and -not $env:ChocolateyForce) {
  Write-Host "Seelen UI $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
