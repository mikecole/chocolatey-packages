$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'MusicPlayer2 is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'musicplayer2'
  url64bit       = 'https://github.com/zhongyang219/MusicPlayer2/releases/download/V2.78/MusicPlayer2_V2.78_x64.zip'
  checksum64     = '195fa94c281f95b50658875f604e23852ed7559bae966fb9136df7f5226df839'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# Keep the settings in the user's profile, also when it is first started as an administrator
Set-Content -LiteralPath (Join-Path $tools 'MusicPlayer2_x64\global_cfg.ini') -Value "[config]`r`nportable_mode = false" -Encoding Ascii

# No command, just a Start menu shortcut
$program = Join-Path $tools 'MusicPlayer2_x64\MusicPlayer2.exe'
Get-ChildItem -LiteralPath $tools -Filter *.exe -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\MusicPlayer2.lnk" -TargetPath $program
