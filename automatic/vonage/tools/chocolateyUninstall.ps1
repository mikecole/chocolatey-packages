$ErrorActionPreference = 'Stop'

# The installer adds two entries, <product code> and <product code>.msq; only the first is the MSI's own.
# A copy that a user installed only for themselves is called "Vonage Business", and is left alone.
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Vonage Business (Machine*' | Where-Object { $_.PSChildName -match '^\{[0-9A-F-]{36}\}$' }
if ($keys.Count -eq 0) {
  Write-Warning 'Vonage Business is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

Uninstall-ChocolateyPackage -PackageName 'vonage' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File ''
