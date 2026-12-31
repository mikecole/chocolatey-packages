$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Hello Minecraft! Launcher.lnk" -Force -ErrorAction SilentlyContinue
