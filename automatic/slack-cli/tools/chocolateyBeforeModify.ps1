# A running Slack CLI keeps its files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process slack -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Slack CLI.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
