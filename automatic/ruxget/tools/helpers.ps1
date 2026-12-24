# Ruxget installs for the current user, always in this folder
$ruxgetFolder = Join-Path $env:LOCALAPPDATA 'Programs\Shiying'
$ruxgetKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\ShiyingDesktop'
$ruxgetShortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'Ruxget.lnk'

# The setup can't replace or remove the app while it's running
function Stop-Ruxget {
  [array] $running = Get-Process 'Ruxget', 'aria2c' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$ruxgetFolder\*" }
  if ($running) {
    Write-Host 'Closing Ruxget'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}
