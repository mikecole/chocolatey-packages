# Runs before an upgrade or uninstall. BatteryHub normally stays running in the tray, which locks its exe.
$exe = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'BatteryHub.exe'

[array] $running = Get-Process 'BatteryHub' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe }
if ($running) {
  Write-Host 'Closing BatteryHub'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
