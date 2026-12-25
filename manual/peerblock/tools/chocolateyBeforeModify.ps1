# Runs before an upgrade or uninstall, because PeerBlock can't be replaced or removed while it runs
[array] $running = Get-Process 'peerblock' -ErrorAction SilentlyContinue
if ($running) {
  Write-Host 'Closing PeerBlock'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
