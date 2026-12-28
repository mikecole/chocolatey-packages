# A running server keeps its program files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process GarnetServer, Garnet.worker -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping the Garnet server.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
