# Runs before an upgrade or uninstall. An open DataCleaner locks its files.
$jar = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'DataCleaner'

[array] $running = Get-CimInstance Win32_Process -Filter "Name = 'java.exe' OR Name = 'javaw.exe'" | Where-Object { $_.CommandLine -like "*$jar*" }
if ($running) {
  Write-Host 'Closing DataCleaner'
  $running | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Start-Sleep -Seconds 2
}
