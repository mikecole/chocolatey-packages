# OfficeCLI keeps running in the background while a file is open, and then its program file is in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process officecli -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping OfficeCLI.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
