# A running server keeps its program files in use
$list = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'installed.txt'
if (Test-Path -LiteralPath $list) {
  $folder = @(Get-Content -LiteralPath $list -Encoding UTF8)[0]
  $running = Get-Process Kavita -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Stopping the Kavita server.'
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}
