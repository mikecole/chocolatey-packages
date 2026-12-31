$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Scarab is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'scarab'
  url64bit       = 'https://github.com/fifty-six/Scarab/releases/download/v2.7.0.0/windows.zip'
  checksum64     = '5f243d82ac141ef9de7b1eca9af91c7fa6fbe970cdaa21354517b0087d863723'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# An app with a window: no command, just a Start menu shortcut
$program = Join-Path $tools 'Scarab.exe'
New-Item "$program.ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Scarab.lnk" -TargetPath $program -WorkingDirectory $tools
