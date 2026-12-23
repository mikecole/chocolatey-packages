$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'rexuiz'
  unzipLocation  = $toolsDir
  # Has both the 64-bit and the 32-bit game, but this package only sets up the 64-bit one
  url64bit       = 'https://sourceforge.net/projects/rexuiz/files/Rexuiz-2.5.5-260531.zip/download'
  checksum64     = '93a2039174df3b2aed5f697e0b5793ef69b650a9b8e05554ef0235b3aa3bb8b9'
  checksumType64 = 'sha256'
}

# Files from the previous version that the new one no longer has must not stay in the game's data folder
$gameDir = Join-Path $toolsDir 'Rexuiz'
if (Test-Path $gameDir) { Remove-Item $gameDir -Recurse -Force }

Install-ChocolateyZipPackage @packageArgs

$exe = Join-Path $gameDir 'rexuiz-sdl-x86_64.exe'
if (-not (Test-Path $exe)) { throw 'rexuiz-sdl-x86_64.exe not found in the zip' }

# Not for 64-bit Windows, or not needed to play
foreach ($item in '*.app', '*linux*', 'RexuizLauncher*', 'rexuiz-win*-dedicated.cmd', 'rexuiz-sdl-i686.exe', 'bin32', 'server', 'mapeditor') {
  Get-Item (Join-Path $gameDir $item) -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force
}

# A game with a window: no shims, just a Start menu shortcut
Get-ChildItem $gameDir -Recurse -Filter *.exe | ForEach-Object { New-Item "$($_.FullName).ignore" -Type File -Force | Out-Null }

# -mygames keeps settings in the user's Documents\My Games, because this folder is replaced by upgrades
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Rexuiz.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -Arguments '-mygames' -WorkingDirectory $gameDir
