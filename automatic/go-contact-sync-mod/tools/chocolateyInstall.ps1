$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'go-contact-sync-mod'
  fileType       = 'msi'
  url            = 'https://sourceforge.net/projects/googlesyncmod/files/Releases/4.3.0/SetupGCSM-4.3.0.msi/download'
  checksum       = '79d9a7758b6853e059889096126ba512bc665e719c4fdd443620ae42d2450096'
  checksumType   = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\go-contact-sync-mod.$env:ChocolateyPackageVersion.MsiInstall.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'GO Contact Sync Mod'
}

# It can run in the background, and Windows Installer doesn't close it in silent mode
Get-Process GOContactSync -ErrorAction SilentlyContinue | Stop-Process -Force

Install-ChocolateyPackage @packageArgs
