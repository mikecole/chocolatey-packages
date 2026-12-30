$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'win11debloat' -Path (Join-Path $tools 'win11debloat.cmd')
Remove-Item "$([Environment]::GetFolderPath('CommonPrograms'))\Win11Debloat.lnk" -Force -ErrorAction SilentlyContinue
