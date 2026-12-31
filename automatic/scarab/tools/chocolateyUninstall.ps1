$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Scarab.lnk" -Force -ErrorAction SilentlyContinue
