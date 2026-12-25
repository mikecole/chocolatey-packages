$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Uninstall-BinFile -Name 'zowe' -Path (Join-Path $toolsDir 'zowe.cmd')
