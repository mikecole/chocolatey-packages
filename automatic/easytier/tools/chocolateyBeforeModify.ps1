# A running EasyTier keeps its program files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process easytier-core, easytier-cli, easytier-web, easytier-web-embed -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping EasyTier.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
