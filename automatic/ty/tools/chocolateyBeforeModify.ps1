# A running ty keeps its program file in use, and editors keep its language server running
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process ty -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping ty.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
