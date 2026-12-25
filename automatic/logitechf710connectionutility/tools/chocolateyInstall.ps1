$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$exe = Join-Path $toolsDir 'F710ConnectUtility.exe'

$packageArgs = @{
  packageName  = 'logitechf710connectionutility'
  fileFullPath = $exe
  url          = 'https://download01.logi.com/web/ftp/pub/techsupport/joystick/F710ConnectUtility_2.15.264.exe'
  checksum     = 'e8b3400acad4c3563d8ce6abb564a3d29f24e04cd9b44962819392b07b31e67a'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
New-Item "$exe.ignore" -ItemType File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Logitech F710 Connection Utility.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
