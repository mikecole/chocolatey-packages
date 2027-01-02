# The setup and the uninstaller stop with exit code 1 while the app is running
function Stop-LyricsFinder {
  [array] $running = Get-Process 'LyricsFinder' -ErrorAction SilentlyContinue
  if ($running) {
    Write-Host 'Closing MediaHuman Lyrics Finder'
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}
