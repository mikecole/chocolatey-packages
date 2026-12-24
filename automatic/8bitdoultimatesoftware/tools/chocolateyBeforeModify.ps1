# Runs before an upgrade or uninstall, which can't replace or remove the program while it's running
$folder = Join-Path (Get-ToolsLocation) '8BitDoUltimateSoftware'

[array] $running = Get-Process '8BitDo Ultimate Software' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $folder }
if ($running) {
  Write-Host 'Closing 8BitDo Ultimate Software'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
