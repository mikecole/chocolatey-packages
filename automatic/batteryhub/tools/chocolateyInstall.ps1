$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The portable build, because the installer only installs for the current user, and refuses to run when
# an elevated prompt belongs to a different account than the desktop
$packageArgs = @{
  packageName    = 'batteryhub'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/BigTiger12688/BatteryHub/releases/download/V1.3.2/BatteryHub-1.3.2-windows-x64.zip'
  checksum64     = '41a923359b91caef2dd26096773119b7e171c7e12084a146901185d0863ed8dc'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# A tray app: no shim, just a Start menu shortcut
$exe = Join-Path $toolsDir 'BatteryHub.exe'
if (-not (Test-Path $exe)) { throw 'BatteryHub.exe not found in the zip' }
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'BatteryHub.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
