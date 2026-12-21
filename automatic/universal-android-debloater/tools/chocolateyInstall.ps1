$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$exe = Join-Path $toolsDir 'uad-ng.exe'

$packageArgs = @{
  packageName    = 'universal-android-debloater'
  fileFullPath64 = $exe
  url64bit       = 'https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation/releases/download/v1.3.1/uad-ng-windows.exe'
  checksum64     = 'fd0a0cf3fa9b3b1c3b0bac8f93c4a6f79b7e53b2860fc6bb1dfc5a75cd3afb67'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# A GUI app: no shim, just a Start menu shortcut
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'UAD-ng.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
