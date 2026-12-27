$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\KoboldCpp.lnk" -Force -ErrorAction SilentlyContinue
