# A running TinyWiiBackupManager keeps its files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process TinyWiiBackupManager -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing TinyWiiBackupManager.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
