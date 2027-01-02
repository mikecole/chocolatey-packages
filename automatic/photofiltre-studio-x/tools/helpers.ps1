function Stop-PhotoFiltre {
  [array] $running = Get-Process 'pfstudiox' -ErrorAction SilentlyContinue
  if ($running) {
    Write-Host 'Closing PhotoFiltre Studio X'
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}
