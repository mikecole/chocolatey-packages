$appDir  = Join-Path $env:ProgramFiles 'Wiki.js'
$dataDir = Join-Path $env:ProgramData 'Wiki.js'
$config  = Join-Path $dataDir 'config.yml'

# Stops a Wiki.js that the wikijs command started, because it keeps its files in use
function Stop-WikiJs {
  $running = @(Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" | Where-Object { $_.CommandLine -like "*$appDir\backend*" })
  if (-not $running) { return }
  Write-Warning 'Stopping Wiki.js.'
  foreach ($process in $running) { Stop-Process -Id $process.ProcessId -Force -ErrorAction SilentlyContinue }
  Wait-Process -Id $running.ProcessId -Timeout 15 -ErrorAction SilentlyContinue
  # The command ends by itself once its server is gone
  Get-Process wikijs -ErrorAction SilentlyContinue | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
