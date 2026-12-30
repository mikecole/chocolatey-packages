$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'ktlint' -Path (Join-Path $tools 'ktlint.cmd')
