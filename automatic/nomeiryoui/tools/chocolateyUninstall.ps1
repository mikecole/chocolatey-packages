$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\No!! MeiryoUI.lnk" -Force -ErrorAction SilentlyContinue
