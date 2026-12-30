$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'gdre_tools' -Path (Join-Path $tools 'gdre_tools.cmd')
Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Godot RE Tools.lnk') -Force -ErrorAction SilentlyContinue
