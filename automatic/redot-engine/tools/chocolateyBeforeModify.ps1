# A running Redot keeps its files in use
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'redot'
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Redot.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
