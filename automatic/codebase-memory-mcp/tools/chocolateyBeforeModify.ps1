# codebase-memory-mcp keeps running in the background, and then its program file is in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process codebase-memory-mcp -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Stopping codebase-memory-mcp. Restart your coding agents afterwards.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
