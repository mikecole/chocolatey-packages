$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'dependency-check' -Path (Join-Path $tools 'dependency-check.cmd')
