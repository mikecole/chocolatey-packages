$ErrorActionPreference = 'Stop'

# The app updates itself, so it can already be at this version or a newer one
$version = [version] '8.4.15.14706'
$installed = Get-UninstallRegistryKey -SoftwareName 'CyberGhost 8' | Select-Object -First 1
if ($installed -and [version] $installed.DisplayVersion -ge $version -and -not $env:ChocolateyForce) {
  Write-Host "CyberGhost $($installed.DisplayVersion) is already installed"
  return
}

$packageArgs = @{
  packageName    = 'cyberghost-vpn'
  fileType       = 'exe'
  url            = 'https://download.cyberghostvpn.com/windows/webinstaller/8/WebInstaller.exe'
  checksum       = '3a18d5fd76abcfe537d78457dab4797231af313028b5594231f019245c5f7a74'
  checksumType   = 'sha256'
  silentArgs     = '/upgrade'
  validExitCodes = @(0)
  softwareName   = 'CyberGhost 8'
}

Install-ChocolateyPackage @packageArgs

if (-not (Get-UninstallRegistryKey -SoftwareName 'CyberGhost 8')) { throw 'The installer closed without installing CyberGhost' }
