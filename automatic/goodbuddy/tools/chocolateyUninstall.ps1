$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'GoodBuddy*'
if ($keys.Count -eq 0) {
  Write-Warning 'GoodBuddy is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

Uninstall-GoodBuddy $keys[0].PSPath
