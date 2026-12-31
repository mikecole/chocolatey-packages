$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'tinywiibackupmanager'
  fileFullPath   = Join-Path $tools 'TinyWiiBackupManager.exe'
  url            = 'https://github.com/mq1/TinyWiiBackupManager/releases/download/v6.3.0/TinyWiiBackupManager-v6.3.0-windows-x86.exe'
  checksum       = '165c3500221ac4e323352cc2e68cf139f6ce7371e6659ad6085b020def649c91'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/mq1/TinyWiiBackupManager/releases/download/v6.3.0/TinyWiiBackupManager-v6.3.0-windows-x64.exe'
  checksum64     = 'b279df2043e59c6da51e3d76f0654e92d47abc27b04aa2f3584bd0ba53cb0a19'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# No command, just a Start menu shortcut
$program = Join-Path $tools 'TinyWiiBackupManager.exe'
New-Item "$program.ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\TinyWiiBackupManager.lnk" -TargetPath $program
