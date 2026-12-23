# Runs before an upgrade or uninstall. The silent uninstaller never finishes while the app is running.
[array] $running = Get-Process 'StrokesPlus.net' -ErrorAction SilentlyContinue
if ($running) {
  Write-Host 'Closing StrokesPlus.net'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
