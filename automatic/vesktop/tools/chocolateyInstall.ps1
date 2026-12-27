$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Vesktop is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'vesktop'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Vencord/Vesktop/releases/download/v1.7.3/Vesktop-Setup-1.7.3.exe'
  checksum64     = '70467bc7051f30741b10d217e58ae9745683f9ee35c345baaba402518a196508'
  checksumType64 = 'sha256'
  silentArgs     = '/S /currentuser'
  validExitCodes = @(0)
  softwareName   = 'Vesktop *'
}

# The app updates itself, so it can be newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '1.7.3' -and -not $env:ChocolateyForce) {
  Write-Host "Vesktop $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
