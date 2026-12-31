$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\MusicPlayer2.lnk" -Force -ErrorAction SilentlyContinue
