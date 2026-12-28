$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Tracy.lnk" -Force -ErrorAction SilentlyContinue
