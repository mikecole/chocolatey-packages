$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

$setup = Join-Path $toolsDir 'GoodBuddy-setup.exe'
$packageArgs = @{
  packageName    = 'goodbuddy'
  fileFullPath   = $setup
  url64bit       = 'https://github.com/mesalogo/goodbuddy/releases/download/v0.19.0/GoodBuddy-0.19.0-windows-x64-setup.exe'
  checksum64     = 'd0a6773d047cc483570bf611ad0b2cd770e8d0ffbb9dfe37ec04ef5ccadf5c77'
  checksumType64 = 'sha256'
}
Get-ChocolateyWebFile @packageArgs | Out-Null

# When there is an older version, the installer tries to remove it, but fails and then waits on a message box.
# That version's own uninstaller does work, so run it first, now that the download is ready.
[array] $existing = Get-UninstallRegistryKey -SoftwareName 'GoodBuddy*' | Where-Object { $_.PSPath -like '*HKEY_LOCAL_MACHINE*' }
if ($existing.Count -eq 1) {
  Write-Host "Removing $($existing[0].DisplayName) first. Your data and settings are kept."
  Uninstall-GoodBuddy $existing[0].PSPath
}

# /allusers: it would otherwise install for the current user only
Install-ChocolateyInstallPackage -PackageName 'goodbuddy' -FileType 'exe' -File64 $setup `
  -SilentArgs '/allusers /S' -ValidExitCodes @(0)
Remove-Item $setup -Force -ErrorAction SilentlyContinue
