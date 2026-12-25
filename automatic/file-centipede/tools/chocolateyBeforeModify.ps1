# Runs before an upgrade or uninstall. File Centipede stays open in the tray, which locks its files.
$appDir = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'app'

[array] $running = Get-Process 'fileu', 'filec' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$appDir\*" }
if ($running) {
  Write-Host 'Closing File Centipede'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
