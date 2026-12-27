# A running QuestDB keeps its program files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Stop the services that were set up with this copy of QuestDB
$services = Get-CimInstance Win32_Service | Where-Object { $_.PathName -like "*$folder\*" -and $_.State -ne 'Stopped' }
if ($services) {
  Write-Warning 'Stopping the QuestDB service.'
  $services | ForEach-Object { Stop-Service -Name $_.Name -Force }
}

$running = Get-Process questdb, java -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping QuestDB.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
