$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Defold.lnk" -Force -ErrorAction SilentlyContinue
