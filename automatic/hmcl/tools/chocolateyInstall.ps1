$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName  = 'hmcl'
  fileFullPath = Join-Path $tools 'HMCL.exe'
  url          = 'https://github.com/HMCL-dev/HMCL/releases/download/v3.17.3/HMCL-3.17.3.exe'
  checksum     = '1e5141a1bf2385a5300d0229747cbd615c6cc76b10baedb4240caac752adb5a0'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# No command, just a Start menu shortcut
New-Item "$($packageArgs.fileFullPath).ignore" -ItemType File -Force | Out-Null
$shortcut = "$([Environment]::GetFolderPath('CommonPrograms'))\Hello Minecraft! Launcher.lnk"
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $packageArgs.fileFullPath

# HMCL keeps its settings in the folder that it starts in. Set that here, because
# Install-ChocolateyShortcut would make a folder that is really called %USERPROFILE%.
$link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
$link.WorkingDirectory = '%USERPROFILE%'
$link.Save()
