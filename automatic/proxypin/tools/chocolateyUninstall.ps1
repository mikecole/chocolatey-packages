$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\ProxyPin.lnk" -Force -ErrorAction SilentlyContinue
