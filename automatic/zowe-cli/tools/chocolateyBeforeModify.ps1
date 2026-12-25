$ErrorActionPreference = 'Stop'

# The Zowe daemon keeps files of this package open
$main = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'node_modules\@zowe\cli\lib\main.js'
Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($main) } | ForEach-Object {
  Write-Host 'Stopping Zowe CLI'
  Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
}
