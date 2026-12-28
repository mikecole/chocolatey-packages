$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

$packageArgs = @{
  packageName    = 'rclonebrowser'
  fileType       = 'exe'
  softwareName   = 'Rclone Browser*'
  url            = 'https://github.com/kapitainsky/RcloneBrowser/releases/download/1.8.0/rclone-browser-1.8.0-a0b66c6-windows-32-bit.exe'
  checksum       = 'fcd5d4255cab8537223bb1718327c31c401ad9bc36522732b1acb8bb7096ed67'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/kapitainsky/RcloneBrowser/releases/download/1.8.0/rclone-browser-1.8.0-a0b66c6-windows-64-bit.exe'
  checksum64     = '5b04bfcb899bfc53bed5b56208d4025e4f0135952900de21c3ed485363637ceb'
  checksumType64 = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
}
Close-RcloneBrowser
Install-ChocolateyPackage @packageArgs
