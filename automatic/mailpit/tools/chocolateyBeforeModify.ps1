# A running Mailpit keeps its program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process mailpit -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping Mailpit. Start it again afterwards.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
