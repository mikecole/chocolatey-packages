$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'AWS VPN Client' | Where-Object { $_.PSChildName -match '^\{[0-9A-F-]{36}\}$' }
if ($keys.Count -eq 0) {
  Write-Warning 'AWS VPN Client is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayVersion -join ', ')"
  return
}

Uninstall-ChocolateyPackage -PackageName 'aws-vpn-client' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File ''
