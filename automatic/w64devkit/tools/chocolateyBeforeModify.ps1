# A running w64devkit, or a tool that it started, keeps its program file in use
$folder = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'w64devkit'
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing w64devkit.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
