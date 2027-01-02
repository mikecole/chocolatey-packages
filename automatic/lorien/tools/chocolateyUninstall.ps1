$ErrorActionPreference = 'Stop'

Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Lorien.lnk') -Force -ErrorAction SilentlyContinue
