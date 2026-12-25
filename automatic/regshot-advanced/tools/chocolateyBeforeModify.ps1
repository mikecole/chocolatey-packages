$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

[array] $running = Get-Process 'Regshot-x64-Unicode-dbg' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $toolsDir }
if ($running) {
  Write-Host 'Closing Regshot Advanced'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
