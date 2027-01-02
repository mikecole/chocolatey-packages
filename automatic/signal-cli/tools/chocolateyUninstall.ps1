$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'signal-cli' -Path (Join-Path $tools 'signal-cli\bin\signal-cli.bat')
