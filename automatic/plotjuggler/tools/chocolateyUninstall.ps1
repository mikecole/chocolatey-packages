$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\PlotJuggler.lnk" -Force -ErrorAction SilentlyContinue
