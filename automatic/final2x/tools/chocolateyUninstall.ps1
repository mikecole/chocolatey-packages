$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Final2x.lnk" -Force -ErrorAction SilentlyContinue
