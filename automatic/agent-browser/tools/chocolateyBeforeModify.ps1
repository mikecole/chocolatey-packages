# agent-browser keeps running in the background, and then its program file is in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process agent-browser -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping agent-browser.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
