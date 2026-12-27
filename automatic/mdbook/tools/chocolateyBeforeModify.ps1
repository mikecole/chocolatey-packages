# A running "mdbook serve" keeps the program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process mdbook -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping mdBook. Start it again afterwards.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
