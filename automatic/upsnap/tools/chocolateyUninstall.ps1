$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'upsnap' -Path (Join-Path $tools 'upsnap.cmd')
