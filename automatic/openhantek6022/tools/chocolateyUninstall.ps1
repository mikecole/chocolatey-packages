$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\OpenHantek6022.lnk" -Force -ErrorAction SilentlyContinue
