# HMCL runs in Java, which keeps the program file in use
$program = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'HMCL.exe'
$running = Get-CimInstance Win32_Process -Filter "Name = 'java.exe' OR Name = 'javaw.exe' OR Name = 'HMCL.exe'" -ErrorAction SilentlyContinue |
  Where-Object { "$($_.CommandLine)".IndexOf($program, [StringComparison]::OrdinalIgnoreCase) -ge 0 }
if ($running) {
  Write-Warning 'Closing HMCL.'
  $running | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Wait-Process -Id $running.ProcessId -Timeout 15 -ErrorAction SilentlyContinue
}
