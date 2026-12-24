# The setup and the uninstaller stop with exit code 1 while the app is running
function Stop-VpnUnlimited {
  [array] $running = Get-Process 'vpn-unlimited' -ErrorAction SilentlyContinue
  if ($running) {
    Write-Host 'Closing VPN Unlimited'
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}
