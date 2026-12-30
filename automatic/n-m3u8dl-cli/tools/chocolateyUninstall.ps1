$ErrorActionPreference = 'Stop'

# The program's logs aren't part of the package, so Chocolatey wouldn't remove them
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
Remove-Item -LiteralPath (Join-Path $tools 'Logs') -Recurse -Force -ErrorAction SilentlyContinue
