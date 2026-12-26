$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'iExplorer is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '5.0.14'
$installed = Get-UninstallRegistryKey -SoftwareName 'iExplorer 5*' | Where-Object { $_.UninstallString -match '\\uninstall\.exe' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "iExplorer $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'iexplorer'
  fileType       = 'exe'
  url64bit       = 'https://macroplant.com/iexplorer/download/pc/5.0.14'
  checksum64     = '552214251e22cabe101be3d79f1840afadd4a2d6eb0d9bbf95d1fe92b91eb58a'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'iExplorer 5*'
}

Install-ChocolateyPackage @packageArgs
