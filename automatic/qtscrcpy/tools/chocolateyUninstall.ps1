$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\QtScrcpy.lnk" -Force -ErrorAction SilentlyContinue
