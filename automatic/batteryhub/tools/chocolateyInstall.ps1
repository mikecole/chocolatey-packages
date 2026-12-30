$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The portable build, because the installer only installs for the current user, and refuses to run when
# an elevated prompt belongs to a different account than the desktop
$packageArgs = @{
  packageName    = 'batteryhub'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/BigTiger12688/BatteryHub/releases/download/V1.3.1/BatteryHub-1.3.1-windows-x64.zip'
  checksum64     = '1cc2dc52e9fcab00341e4ae9835d37416abc93e7b90fc45b3adbd06e28de5263'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# A tray app: no shim, just a Start menu shortcut
$exe = Join-Path $toolsDir 'BatteryHub.exe'
if (-not (Test-Path $exe)) { throw 'BatteryHub.exe not found in the zip' }
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'BatteryHub.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
