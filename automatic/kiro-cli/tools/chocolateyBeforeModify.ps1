# A running Kiro CLI keeps its program file in use
$program = "$env:ProgramFiles\Kiro-Cli\kiro-cli.exe"
$running = Get-Process kiro-cli -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $program }
if ($running) {
  Write-Warning 'Closing Kiro CLI.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
