$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\MusicPlayer2.lnk" -Force -ErrorAction SilentlyContinue

# MusicPlayer2 makes these shortcuts itself
$shell = New-Object -ComObject WScript.Shell
foreach ($folder in 'Programs', 'DesktopDirectory') {
  $shortcut = Join-Path ([Environment]::GetFolderPath($folder)) 'MusicPlayer2.lnk'
  if ((Test-Path -LiteralPath $shortcut) -and $shell.CreateShortcut($shortcut).TargetPath -like '*\lib\musicplayer2\*') { Remove-Item -LiteralPath $shortcut -Force }
}
