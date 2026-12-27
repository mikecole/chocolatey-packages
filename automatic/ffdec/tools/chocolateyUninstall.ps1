$ErrorActionPreference = 'Stop'

Uninstall-BinFile -Name 'ffdec-cli'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'JPEXS Free Flash Decompiler*' | Where-Object { $_.PSChildName -match '^\{[0-9A-F-]{36}\}$' }
if ($keys.Count -eq 0) {
  Write-Warning 'JPEXS Free Flash Decompiler is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

Uninstall-ChocolateyPackage -PackageName 'ffdec' -FileType 'msi' -SilentArgs "$($keys[0].PSChildName) /qn /norestart" -ValidExitCodes @(0, 1605, 1614, 1641, 3010) -File ''
