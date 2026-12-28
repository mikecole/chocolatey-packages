$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Mayo.lnk" -Force -ErrorAction SilentlyContinue
