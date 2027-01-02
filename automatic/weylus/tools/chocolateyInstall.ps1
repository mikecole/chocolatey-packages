$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Weylus for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'weylus'
  url64bit       = 'https://github.com/H-M-H/Weylus/releases/download/v0.11.4/Windows.zip'
  checksum64     = '99e37ed45c138480f5884ea355b149a171f3879fd42f4554e7a034d8ae1f14ba'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

$program = Join-Path $tools 'weylus.exe'
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Weylus.lnk'
# It also opens a console window, which would cover the app, so start that one minimized
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $program -WorkingDirectory '%USERPROFILE%' -Description 'Uses a tablet or phone as a touch screen' -WindowStyle 7
