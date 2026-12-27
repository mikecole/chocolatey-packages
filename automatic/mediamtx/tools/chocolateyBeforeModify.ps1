# A running MediaMTX keeps its program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process mediamtx -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq "$folder\mediamtx.exe" }
if ($running) {
  Write-Warning 'Stopping MediaMTX. Start it again afterwards.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
