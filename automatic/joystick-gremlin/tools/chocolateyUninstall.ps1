$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Joystick Gremlin.lnk" -Force -ErrorAction SilentlyContinue
