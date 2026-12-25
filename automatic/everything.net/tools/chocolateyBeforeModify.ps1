# Runs before an upgrade or uninstall. A running Everything.NET locks its files.
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'Everything.NET'

[array] $running = Get-Process 'EverythingNET' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $folder }
if ($running) {
  Write-Host 'Closing Everything.NET'
  $running | ForEach-Object { $_.CloseMainWindow() | Out-Null }
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
  $running | Where-Object { -not $_.HasExited } | Stop-Process -Force
  Start-Sleep -Seconds 1
}
