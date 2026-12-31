$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\PeerBanHelper.lnk" -Force -ErrorAction SilentlyContinue
