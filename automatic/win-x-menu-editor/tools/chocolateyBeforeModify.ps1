# Runs before an upgrade or uninstall. A running program locks its files.
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

[array] $running = Get-Process 'WinXEditor' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $toolsDir }
if ($running) {
  Write-Host 'Closing Win+X Menu Editor'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
