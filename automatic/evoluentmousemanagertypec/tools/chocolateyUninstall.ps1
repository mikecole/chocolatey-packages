$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Evoluent Mouse Manager*'
if ($keys.Count -eq 0) {
  Write-Warning 'Evoluent Mouse Manager is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# For an MSI, the registry key's name is its product code
Uninstall-ChocolateyPackage -PackageName 'evoluentmousemanagertypec' -FileType 'msi' `
  -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 3010, 1605, 1614, 1641)
