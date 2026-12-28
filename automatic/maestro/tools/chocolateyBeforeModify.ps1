# A running Maestro keeps its files in use
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'maestro'
[array] $running = Get-CimInstance Win32_Process -Filter "Name = 'java.exe'" | Where-Object { $_.CommandLine -like "*$folder\*" }
if ($running) {
  Write-Warning 'Stopping Maestro.'
  $running | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Start-Sleep -Seconds 2
}
