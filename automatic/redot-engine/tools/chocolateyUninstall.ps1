$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$folder = Join-Path $tools 'redot'
Uninstall-BinFile -Name 'redot' -Path (Join-Path $folder 'redot.exe')
Uninstall-BinFile -Name 'redot-console' -Path (Join-Path $folder 'redot.console.exe')
Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Redot Engine.lnk" -Force -ErrorAction SilentlyContinue
