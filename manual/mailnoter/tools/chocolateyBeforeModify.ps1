# Runs before an upgrade or uninstall, because a running MailNoter locks its exe
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

[array] $running = Get-Process 'MailNoter*' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $toolsDir }
if ($running) {
  Write-Host 'Closing MailNoter'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
