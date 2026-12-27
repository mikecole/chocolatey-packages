# A running MuJoCo keeps its program files in use
$folder = Split-Path -Parent $MyInvocation.MyCommand.Definition
$running = Get-Process simulate, mujoco_studio -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing MuJoCo.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}
