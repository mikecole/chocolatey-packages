$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'iExplorer is only available for 64-bit Windows.' }

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '5.0.22'
$installed = Get-UninstallRegistryKey -SoftwareName 'iExplorer 5*' | Where-Object { $_.UninstallString -match '\\uninstall\.exe' } | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "iExplorer $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'iexplorer'
  fileType       = 'exe'
  url64bit       = 'https://macroplant.com/iexplorer/download/pc/5.0.22'
  checksum64     = '68f218557e4dc8dcffb9a64a98246c05f547d378b53db3e5538cdff7209eae69'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'iExplorer 5*'
}

Install-ChocolateyPackage @packageArgs
