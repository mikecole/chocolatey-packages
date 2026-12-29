# limactl keeps running in the background for each machine, and then its program file is in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process limactl -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping limactl. Start your machines again afterwards.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
