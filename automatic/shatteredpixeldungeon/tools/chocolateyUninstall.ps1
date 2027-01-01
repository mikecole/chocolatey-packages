$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Shattered Pixel Dungeon.lnk" -Force -ErrorAction SilentlyContinue
