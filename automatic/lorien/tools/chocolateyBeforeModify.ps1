# A running Lorien keeps its program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process Lorien -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping Lorien.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
