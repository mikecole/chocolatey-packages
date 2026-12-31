$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has AssetRipper for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'asset-ripper'
  url64bit       = 'https://github.com/AssetRipper/AssetRipper/releases/download/2.1.0/AssetRipper_win_x64.zip'
  checksum64     = 'a564709cf6f18ab649958c9d3673ff43bc90cd38d69380d8900598d98fc5040d'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# It opens a page in the browser: no command, just a Start menu shortcut.
# It writes its log next to the program, where only administrators can write, so the shortcut turns that off.
$program = Join-Path $tools 'AssetRipper.GUI.Free.exe'
New-Item "$program.ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\AssetRipper.lnk" -TargetPath $program -Arguments '--log=false' -WorkingDirectory $tools
