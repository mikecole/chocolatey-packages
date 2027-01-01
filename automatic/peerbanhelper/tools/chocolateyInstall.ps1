$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'PeerBanHelper is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'peerbanhelper'
  url64bit       = 'https://github.com/PBH-BTN/PeerBanHelper/releases/download/v9.7.2/PeerBanHelper_Windows_9.7.2_Portable.zip'
  checksum64     = '9c6511f23e7092ade955f2f09ca18b0dbffdf7bcec86dd3b35347a13729132b4'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# PeerBanHelper keeps its settings in the folder that it is started from, so start it from one in the user's profile
$start = Get-Content -LiteralPath (Join-Path $tools 'PeerBanHelper\1. GUI Mode.bat') -Raw
$changed = $start.Replace('-jar PeerBanHelper.jar', '-jar "%~dp0PeerBanHelper.jar"').Replace('call "%~dp0check_java.bat"', "if not exist `"%LOCALAPPDATA%\PeerBanHelper`" mkdir `"%LOCALAPPDATA%\PeerBanHelper`"`r`ncd /d `"%LOCALAPPDATA%\PeerBanHelper`"`r`ncall `"%~dp0check_java.bat`"")
if ($changed -notmatch '%~dp0PeerBanHelper\.jar' -or $changed -notmatch 'cd /d') { throw 'The start script of PeerBanHelper has changed' }
Set-Content -LiteralPath (Join-Path $tools 'PeerBanHelper\PeerBanHelper.bat') -Value $changed -Encoding Ascii

# No command, just a Start menu shortcut
$program = Join-Path $tools 'PeerBanHelper\PeerBanHelper.bat'
Get-ChildItem -LiteralPath $tools -Filter *.exe -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\PeerBanHelper.lnk" -TargetPath $program -WindowStyle 7 -IconLocation (Join-Path $tools 'PeerBanHelper\icon.ico')
