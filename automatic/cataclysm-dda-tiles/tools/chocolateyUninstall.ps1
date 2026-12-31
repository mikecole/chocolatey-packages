$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Cataclysm Dark Days Ahead.lnk" -Force -ErrorAction SilentlyContinue
