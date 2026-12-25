$ErrorActionPreference = 'Stop'

# The MSI in the installer can have the same name, so only take the installer itself
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Planning for Excel' |
  Where-Object { $_.Publisher -like 'Workday*' -and $_.BundleCachePath }
if ($keys.Count -eq 0) {
  Write-Warning 'Planning for Excel is already uninstalled, or another user installed it'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayVersion -join ', ')"
  return
}

Uninstall-ChocolateyPackage -PackageName 'planningforexcel' -FileType 'exe' `
  -File ([string] $keys[0].BundleCachePath) -SilentArgs '/uninstall /quiet /norestart' -ValidExitCodes @(0, 3010, 1605, 1641)
