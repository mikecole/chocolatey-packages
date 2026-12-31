$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Delta Patcher.lnk" -Force -ErrorAction SilentlyContinue
