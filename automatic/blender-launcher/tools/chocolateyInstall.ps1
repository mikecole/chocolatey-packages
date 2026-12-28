$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'blender-launcher'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/Victor-IX/Blender-Launcher-V2/releases/download/v2.9.0/Blender_Launcher_v2.9.0_Windows_x64.zip'
  checksum64     = '2fbba6b559e042b379f35eb702df9167f0f88d6c1f28a67be97c01980a221b1c'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

$exe = Join-Path $toolsDir 'Blender Launcher.exe'

# A GUI app: no shim, just a Start menu shortcut
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Blender Launcher.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
