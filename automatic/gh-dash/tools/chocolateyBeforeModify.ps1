# A running gh-dash keeps its program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process gh-dash -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping gh-dash.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
