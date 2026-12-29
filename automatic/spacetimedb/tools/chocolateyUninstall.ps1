$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'spacetime' -Path (Join-Path $tools 'spacetimedb-cli.exe')
