# A running ArchiSteamFarm keeps its files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process ArchiSteamFarm -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping ArchiSteamFarm. Start it again afterwards.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
