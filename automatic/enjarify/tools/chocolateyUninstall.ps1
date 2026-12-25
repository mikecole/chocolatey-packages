$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$script = Join-Path $toolsDir 'enjarify.cmd'
Uninstall-BinFile -Name 'enjarify' -Path $script

# Chocolatey doesn't remove the files that the install script and Python created
Get-ChildItem $toolsDir -Directory -Filter 'enjarify-*' | Remove-Item -Recurse -Force
Remove-Item $script -Force -ErrorAction SilentlyContinue
