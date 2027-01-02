# A running tunnel keeps the program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process devtunnel -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Dev Tunnels. This stops the tunnels that it hosts.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
