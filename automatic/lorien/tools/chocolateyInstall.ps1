$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Lorien for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'lorien'
  url64bit       = 'https://github.com/mbrlabs/Lorien/releases/download/v0.6.0/Lorien_v0.6.0_Windows.zip'
  checksum64     = '9402a0ed46968e7156be7bf17f5e8e0fc635f79865e4f58e52fc089aecf4b3a6'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# The folder in the zip has the version in its name
$program = (Get-ChildItem -LiteralPath $tools -Filter 'Lorien.exe' -Recurse | Select-Object -First 1).FullName
if (-not $program) { throw 'The download has no Lorien.exe' }
# Without this, a command prompt would wait until the program is closed
Set-Content -LiteralPath "$program.gui" -Value '' -Encoding Ascii
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Lorien.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $program -WorkingDirectory '%USERPROFILE%' -Description 'Drawing and notes on an endless canvas'
