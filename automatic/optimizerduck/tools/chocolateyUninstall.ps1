$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\optimizerDuck.lnk" -Force -ErrorAction SilentlyContinue
