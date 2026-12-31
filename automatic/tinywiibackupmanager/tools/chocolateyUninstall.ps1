$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\TinyWiiBackupManager.lnk" -Force -ErrorAction SilentlyContinue
