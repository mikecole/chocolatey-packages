# Runs before an upgrade or uninstall. A running PuTTie locks its files.
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'PuTTie'

[array] $running = Get-Process 'puttie' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -eq $folder }
if ($running) {
  # It may have open sessions, so don't end it by force
  throw 'PuTTie is running. Close its windows, then try again.'
}
