$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'blender-launcher'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/Victor-IX/Blender-Launcher-V2/releases/download/v2.8.3/Blender_Launcher_v2.8.3_Windows_x64.zip'
  checksum64     = 'bd33f73a54275e7cb3feafd3c28909b9b3128141eea326c61a3c6e0e4c27d30a'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

$exe = Join-Path $toolsDir 'Blender Launcher.exe'

# A GUI app: no shim, just a Start menu shortcut
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Blender Launcher.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
