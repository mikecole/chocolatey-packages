$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'maestro' -Path (Join-Path $tools 'maestro\bin\maestro.bat')
