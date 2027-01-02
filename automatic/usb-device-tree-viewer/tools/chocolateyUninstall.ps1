$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\USB Device Tree Viewer.lnk" -Force -ErrorAction SilentlyContinue
