$ErrorActionPreference = 'Stop'

Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Backrest.lnk') -Force -ErrorAction SilentlyContinue
