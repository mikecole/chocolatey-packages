$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Logitech Onboard Memory Manager.lnk" -Force -ErrorAction SilentlyContinue
