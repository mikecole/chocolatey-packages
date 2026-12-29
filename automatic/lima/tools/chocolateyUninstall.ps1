$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'lima' -Path (Join-Path $tools 'lima\bin\lima.bat')
