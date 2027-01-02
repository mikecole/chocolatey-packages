$ErrorActionPreference = 'Stop'

Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Weylus.lnk') -Force -ErrorAction SilentlyContinue
