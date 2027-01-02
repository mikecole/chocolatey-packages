$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\w64devkit.lnk" -Force -ErrorAction SilentlyContinue
