$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The portable build, because the installer only installs for the current user, and refuses to run when
# an elevated prompt belongs to a different account than the desktop
$packageArgs = @{
  packageName    = 'batteryhub'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/BigTiger12688/BatteryHub/releases/download/V1.3.0/BatteryHub-1.3.0-windows-x64.zip'
  checksum64     = '8b4c532892c6b74342eb033d502bad66bddebf040ea1cd9f7929ef6c95614231'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# A tray app: no shim, just a Start menu shortcut
$exe = Join-Path $toolsDir 'BatteryHub.exe'
if (-not (Test-Path $exe)) { throw 'BatteryHub.exe not found in the zip' }
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'BatteryHub.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
