$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'ArchiSteamFarm'
Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\ArchiSteamFarm.lnk" -Force -ErrorAction SilentlyContinue
