$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Pok*mon Trading Card Game Live'
if ($keys.Count -eq 0) {
  Write-Warning 'Pokemon TCG Live is already uninstalled, or another user installed it'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# For an MSI, the registry key's name is its product code
Uninstall-ChocolateyPackage -PackageName 'pokemon-tcgl' -FileType 'msi' `
  -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 3010, 1605, 1614, 1641)
