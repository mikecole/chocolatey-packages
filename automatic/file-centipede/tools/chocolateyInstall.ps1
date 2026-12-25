$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'File Centipede is only available for 64-bit Windows.' }

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$appDir = Join-Path $toolsDir 'app'

$packageArgs = @{
  packageName    = 'file-centipede'
  unzipLocation  = $appDir
  url64bit       = 'https://raw.githubusercontent.com/filecxx/FileCentipede/main/release/filecxx_2.91_win_x64.zip'
  checksum64     = '24415873d764c28a5d55c88a60576b7c386e877735261fcd568da819289dff2c'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# These are apps with a window, so they get a shortcut and no command
Get-ChildItem $appDir -Filter '*.exe' -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
$exe = Join-Path $appDir 'fileu.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw 'fileu.exe is not in the archive' }

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'File Centipede.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $appDir
