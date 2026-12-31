# Runs before an upgrade or uninstall. ObinsKit stays running in the tray, which locks its files.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'ObinsKit*' -WarningAction SilentlyContinue
$folders = $keys | Where-Object { $_.UninstallString -match '^"?(.+?\.exe)"?' } | ForEach-Object {
  $null = $_.UninstallString -match '^"?(.+?\.exe)"?'
  Split-Path -Parent $Matches[1]
}

[array] $running = Get-Process 'ObinsKit*' -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -and (Split-Path -Parent $_.Path) -in $folders }
if ($running) {
  Write-Host 'Closing ObinsKit'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}
