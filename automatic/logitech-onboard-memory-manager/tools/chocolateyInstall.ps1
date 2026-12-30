$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Onboard Memory Manager is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'logitech-onboard-memory-manager'
  fileFullPath   = Join-Path $tools 'OnboardMemoryManager.exe'
  url64bit       = 'https://download01.logi.com/web/ftp/pub/techsupport/gaming/OnboardMemoryManager_2.7.4428.exe'
  checksum64     = '4dfa89c46df2da173ecf12021b6f82be56c5d69f8d30182346bd753eb3bed5c1'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# An app with a window: no command, just a Start menu shortcut
New-Item "$($packageArgs.fileFullPath).ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Logitech Onboard Memory Manager.lnk" -TargetPath $packageArgs.fileFullPath -WorkingDirectory $tools
