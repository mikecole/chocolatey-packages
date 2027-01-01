$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\wiliwili.lnk" -Force -ErrorAction SilentlyContinue
