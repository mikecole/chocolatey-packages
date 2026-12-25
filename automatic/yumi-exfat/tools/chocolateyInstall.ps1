$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$exe = Join-Path $toolsDir 'YUMI-exFAT.exe'

$packageArgs = @{
  packageName  = 'yumi-exfat'
  fileFullPath = $exe
  url          = 'https://yumiusb.com/?pdl_download=YUMI/YUMI-exFAT-1.0.5.1.exe'
  checksum     = 'ae141621d4dbdfecdffa64db97ff233d080c1016e84b21e974b78f685e660056'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# This is an app with a window, so it gets a shortcut and no command
New-Item "$exe.ignore" -ItemType File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'YUMI exFAT.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
