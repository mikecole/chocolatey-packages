$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Windows PC Health Check'
if ($keys.Count -eq 0) {
  Write-Warning 'Windows PC Health Check is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# A running app keeps its files in use
$folder = Join-Path $env:LOCALAPPDATA 'PCHealthCheck'
if ($folder) {
  $running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing Windows PC Health Check.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}

Uninstall-ChocolateyPackage -PackageName 'windows-pc-health-check' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010)
