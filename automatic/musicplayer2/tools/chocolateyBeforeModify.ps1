# A running MusicPlayer2 keeps its files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process MusicPlayer2 -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing MusicPlayer2.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
