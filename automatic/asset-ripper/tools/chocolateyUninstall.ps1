$ErrorActionPreference = 'Stop'

Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\AssetRipper.lnk" -Force -ErrorAction SilentlyContinue

# What AssetRipper itself writes next to the program
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
Remove-Item "$tools\AssetRipper.Settings.json", "$tools\AssetRipper_*.log" -Force -ErrorAction SilentlyContinue
