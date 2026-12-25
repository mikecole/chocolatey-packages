$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'diff-highlight'

# Chocolatey doesn't remove the file that the install script created
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Remove-Item (Join-Path $toolsDir 'diff-highlight') -Force -ErrorAction SilentlyContinue
