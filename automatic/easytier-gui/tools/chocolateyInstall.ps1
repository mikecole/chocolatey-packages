$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'easytier-gui'
  fileType       = 'exe'
  url            = 'https://github.com/EasyTier/EasyTier/releases/download/v2.7.2/easytier-gui_2.7.2_x86-setup.exe'
  checksum       = '8afdd261ca63d205403d82fc90eed8ade0b1a3a1c70eeed79fe8f4519e0b62e6'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/EasyTier/EasyTier/releases/download/v2.7.2/easytier-gui_2.7.2_x64-setup.exe'
  checksum64     = '6143311c41bf0ef3b7e455db729637781e876eb532ac02cf01a3f346f3c573b6'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'easytier-gui'
}

# It can be installed already, and newer than this package
[array] $keys = Get-UninstallRegistryKey -SoftwareName $packageArgs.softwareName
$installed = $keys | Where-Object { $_.DisplayVersion -match '^\d+(\.\d+)+$' } | ForEach-Object { [version] $_.DisplayVersion } |
  Sort-Object -Descending | Select-Object -First 1
if ($installed -and $installed -ge [version] '2.7.2' -and -not $env:ChocolateyForce) {
  Write-Host "EasyTier $installed is already installed."
  return
}

Install-ChocolateyPackage @packageArgs
