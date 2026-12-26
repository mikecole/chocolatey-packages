$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Uninstall-BinFile -Name 'btop' -Path (Join-Path $toolsDir 'btop4win\btop4win.exe')

# btop makes or changes these itself, so Chocolatey would leave them behind
Remove-Item (Join-Path $toolsDir 'btop4win\btop.conf'), (Join-Path $toolsDir 'btop4win\btop.log') -Force -ErrorAction SilentlyContinue
