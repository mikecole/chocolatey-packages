# A running download keeps the program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process N_m3u8DL-CLI -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping N_m3u8DL-CLI.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
