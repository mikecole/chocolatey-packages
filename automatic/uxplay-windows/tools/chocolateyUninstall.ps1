$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'uxplay-windows' | Where-Object { $_.PSChildName -match '^\{[0-9A-F-]{36}\}$' }
if ($keys.Count -eq 0) {
  Write-Warning 'uxplay-windows is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# The app installs a Bonjour service from its own folder. Leave one from another program alone.
$service = Get-CimInstance Win32_Service -Filter "Name='Bonjour Service'" | Where-Object { $_.PathName -like '*\uxplay-windows\mDNSResponder.exe*' }
if ($service) { Stop-Service -Name 'Bonjour Service' -Force }

# A running app keeps its files in use
$running = Get-Process uxplay-windows, mDNSResponder, uxplay-bluetooth-beacon -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:ProgramFiles\uxplay-windows\*" }
if ($running) {
  Write-Warning 'Closing uxplay-windows.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

if ($service) { & "$env:SystemRoot\System32\sc.exe" delete 'Bonjour Service' | Out-Null }

Uninstall-ChocolateyPackage -PackageName 'uxplay-windows' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File ''

# The app adds this when the user lets it start with Windows, and the uninstaller leaves it behind
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$entry = Get-Item -LiteralPath $run -ErrorAction SilentlyContinue
if ($entry) {
  $entry.GetValueNames() | Where-Object { $entry.GetValue($_) -match '\\uxplay-windows\.exe' } | ForEach-Object { Remove-ItemProperty -LiteralPath $run -Name $_ }
}
