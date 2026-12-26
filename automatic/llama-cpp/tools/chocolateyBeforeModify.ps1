# Windows can't replace the files of a program that is running
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Get-Process -Name 'llama*', 'ggml-rpc-server' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and $_.Path.StartsWith("$toolsDir\", [StringComparison]::OrdinalIgnoreCase) } |
  ForEach-Object {
    Write-Host "Stopping $($_.Name)"
    $_ | Stop-Process -Force -ErrorAction SilentlyContinue
    $_ | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
