$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'diff-so-fancy'

# Chocolatey doesn't remove the file that the install script downloaded
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
Remove-Item -LiteralPath (Join-Path $tools 'diff-so-fancy') -Force -ErrorAction SilentlyContinue
