# A running DDNS-GO keeps its program file in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Stop the services that were set up with this copy of DDNS-GO
$services = Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$folder\*" -and $_.State -ne 'Stopped' }
if ($services) {
  Write-Warning 'Stopping the DDNS-GO service.'
  $services | ForEach-Object { Stop-Service -Name $_.Name -Force }
}

$running = Get-Process ddns-go -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping DDNS-GO.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
