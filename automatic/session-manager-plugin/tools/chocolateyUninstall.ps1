$ErrorActionPreference = 'Stop'

# The installer also adds a hidden entry for the MSI package inside it. Only the main one can uninstall everything
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Session Manager Plugin' | Where-Object { $_.BundleCachePath }
if ($keys.Count -eq 0) {
  Write-Warning 'Session Manager Plugin is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayVersion -join ', ')"
  return
}

Uninstall-ChocolateyPackage -PackageName 'session-manager-plugin' -FileType 'exe' -SilentArgs '/uninstall /quiet /norestart' -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File $keys[0].BundleCachePath
