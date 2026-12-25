# Runs before an upgrade or uninstall. A running JWPxp locks its exe. This asks its windows to close, so
# that it can ask to save open files, and never ends it by force.
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'JWPxp'

[array] $running = Get-Process 'JWPxp' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $folder }
if ($running) {
  Write-Host 'Closing JWPxp'
  $running | ForEach-Object { $_.CloseMainWindow() | Out-Null }
  $running | Wait-Process -Timeout 20 -ErrorAction SilentlyContinue
  if ($running | Where-Object { -not $_.HasExited }) { throw 'JWPxp is still open. Save your files, close it, and try again.' }
}
