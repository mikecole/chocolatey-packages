$ErrorActionPreference = 'Stop'

Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'OpenCore Auxiliary Tools.lnk') -Force -ErrorAction SilentlyContinue
