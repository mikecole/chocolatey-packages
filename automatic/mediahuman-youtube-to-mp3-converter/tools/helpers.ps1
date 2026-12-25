# The setup and the uninstaller stop with exit code 1 while the app is running
function Stop-YouTubeToMP3 {
  [array] $running = Get-Process 'YouTubeToMP3' -ErrorAction SilentlyContinue
  if ($running) {
    Write-Host 'Closing MediaHuman YouTube to MP3 Converter'
    $running | Stop-Process -Force
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}
