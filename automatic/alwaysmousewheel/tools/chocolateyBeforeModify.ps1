# Runs before an upgrade or uninstall. AlwaysMouseWheel stays running in the tray, which locks its exe.
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

[array] $running = Get-Process 'AlwaysMouseWheel*' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $toolsDir }
if ($running) {
  Write-Host 'Closing AlwaysMouseWheel'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
