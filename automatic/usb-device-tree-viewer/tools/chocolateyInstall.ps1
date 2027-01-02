$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'usb-device-tree-viewer'
  url            = 'https://www.uwe-sieber.de/files/UsbTreeView480_Win32.zip'
  checksum       = '83baa7abe12d8e489a6b70b7daa783c366ebcea0a9987f03abc147f28c178a5c'
  checksumType   = 'sha256'
  url64bit       = 'https://www.uwe-sieber.de/files/UsbTreeView480_x64.zip'
  checksum64     = 'bce7e2d861d586904d57f7d6500b91c7931105aba3888ac761c90dc8aedbae06'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# It has a window, so don't keep the terminal waiting for it
$program = Join-Path $tools 'UsbTreeView.exe'
New-Item "$program.gui" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\USB Device Tree Viewer.lnk" -TargetPath $program
