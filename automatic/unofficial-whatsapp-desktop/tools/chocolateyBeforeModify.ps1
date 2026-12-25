# The files can't be replaced or removed while the app is running
$appDir = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'WhatsApp'
[array] $running = Get-Process 'WhatsApp' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$appDir\*" }
if ($running) {
  Write-Host 'Closing WhatsApp Desktop'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
