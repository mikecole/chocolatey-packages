# A running Final2x keeps its files in use
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'final2x'
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Final2x.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
