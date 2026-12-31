$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Audiveris*'
if ($keys.Count -eq 0) {
  Write-Warning 'Audiveris is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# A running app keeps its files in use
$folder = "$($keys[0].InstallLocation)".TrimEnd('\')
if ($folder) {
  $running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
  if ($running) {
    Write-Warning 'Closing Audiveris.'
    $running | Stop-Process -Force -ErrorAction SilentlyContinue
    $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
  }
}

Uninstall-ChocolateyPackage -PackageName 'audiveris' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010)
