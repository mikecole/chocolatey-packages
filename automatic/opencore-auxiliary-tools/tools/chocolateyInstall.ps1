$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has OpenCore Auxiliary Tools for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'opencore-auxiliary-tools'
  url64bit       = 'https://github.com/ic005k/OCAuxiliaryTools/releases/download/20250001/OCAT-Win64.zip'
  checksum64     = '1752a53ed1d781fb815209362704210bb728a6831082aa15f37d71591859add4'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# The helper programs don't need commands
Get-ChildItem -LiteralPath $tools -Filter '*.exe' -Recurse | Where-Object { $_.Name -ne 'OCAuxiliaryTools.exe' } |
  ForEach-Object { Set-Content -LiteralPath "$($_.FullName).ignore" -Value '' -Encoding Ascii }

$program = Join-Path $tools 'OCAT-Win64\OCAuxiliaryTools.exe'
# Without this, a command prompt would wait until the program is closed
Set-Content -LiteralPath "$program.gui" -Value '' -Encoding Ascii
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'OpenCore Auxiliary Tools.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $program -WorkingDirectory '%USERPROFILE%' -Description 'Editor for the settings of the OpenCore boot loader'
