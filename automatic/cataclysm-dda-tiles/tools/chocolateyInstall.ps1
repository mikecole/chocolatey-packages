$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Cataclysm: Dark Days Ahead for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$app = Join-Path $tools 'app'

# Remove the files of the previous version
if (Test-Path -LiteralPath $app) { Remove-Item -LiteralPath $app -Recurse -Force }

$packageArgs = @{
  packageName    = 'cataclysm-dda-tiles'
  url64bit       = 'https://github.com/CleverRaven/Cataclysm-DDA/releases/download/0.I-1/cdda-windows-with-graphics-and-sounds-x64-2026-09-19-2324.zip'
  checksum64     = '35eef993e969a5dfa08019d43b95944fc5fd4299a962a8e7e62580163175f7aa'
  checksumType64 = 'sha256'
  unzipLocation  = $app
}

Install-ChocolateyZipPackage @packageArgs

# No commands, just a Start menu shortcut
Get-ChildItem -LiteralPath $app -Recurse -Filter '*.exe' | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }

# It saves games next to the program, where only administrators can write.
# With an empty --userdir it uses its folder in %LOCALAPPDATA% instead.
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Cataclysm Dark Days Ahead.lnk" -TargetPath (Join-Path $app 'cataclysm-tiles.exe') -Arguments '--userdir ""' -WorkingDirectory $app
