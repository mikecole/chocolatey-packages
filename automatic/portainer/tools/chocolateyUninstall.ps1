$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Uninstall-BinFile -Name 'portainer' -Path (Join-Path $tools 'portainer.cmd')
