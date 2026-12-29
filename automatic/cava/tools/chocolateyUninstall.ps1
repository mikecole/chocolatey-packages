$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'cava' | Where-Object { $_.PSChildName -match '^\{[0-9A-F-]{36}\}$' }
if ($keys.Count -eq 0) {
  Write-Warning 'CAVA is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# A running cava keeps its program file in use
$running = Get-Process cava -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$env:LOCALAPPDATA\cava\*" }
if ($running) {
  Write-Warning 'Closing CAVA.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'cava' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File ''
