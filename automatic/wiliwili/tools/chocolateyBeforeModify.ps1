# A running wiliwili keeps its files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process wiliwili -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing wiliwili.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
