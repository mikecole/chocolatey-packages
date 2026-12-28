# A running Mayo keeps its program files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process mayo, mayo-conv -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Mayo.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
