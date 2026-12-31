$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\SASM.lnk" -Force -ErrorAction SilentlyContinue
