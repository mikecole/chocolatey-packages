$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# A running iPerf3 server would keep its files locked
Get-Process iperf3 -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -like "$toolsDir\*" } |
  Stop-Process -Force -ErrorAction SilentlyContinue
