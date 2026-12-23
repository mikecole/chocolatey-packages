# Runs before an upgrade or uninstall. QuickTextPaste stays running in the tray, which locks its exe.
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

[array] $running = Get-Process 'QuickTextPaste*' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $toolsDir }
if ($running) {
  Write-Host 'Closing QuickTextPaste'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
