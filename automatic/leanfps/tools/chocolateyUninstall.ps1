$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'LeanFPS'
if ($keys.Count -eq 0) {
  Write-Warning 'LeanFPS is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# The uninstaller also has LeanFPS put back the Windows settings it changed
Uninstall-ChocolateyPackage -PackageName 'leanfps' -FileType 'exe' `
  -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) `
  -File ($keys[0].UninstallString -replace '"', '')
