# Runs before an upgrade or uninstall. A running game keeps its file in use
$jar = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'Mindustry.jar'
[array] $running = Get-CimInstance Win32_Process -Filter "Name = 'java.exe' OR Name = 'javaw.exe'" | Where-Object { $_.CommandLine -like "*$jar*" }
if ($running) {
  Write-Warning 'Closing Mindustry.'
  $running | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Start-Sleep -Seconds 2
}
