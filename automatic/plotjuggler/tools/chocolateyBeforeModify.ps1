# A running PlotJuggler keeps its files in use
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'plotjuggler'
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing PlotJuggler.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
