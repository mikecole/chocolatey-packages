$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $tools 'helpers.ps1')

$name = "$(Get-Content -LiteralPath (Join-Path $tools 'installed.txt') -ErrorAction SilentlyContinue)".Trim()
if (-not $name) { $name = 'EdgeTX Companion *' }
Uninstall-Companion $name
