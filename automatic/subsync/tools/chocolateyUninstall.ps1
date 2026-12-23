$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Subtitle Speech Synchronizer'
if ($keys.Count -eq 0) {
  Write-Warning 'subsync is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$packageArgs = @{
  packageName    = 'subsync'
  fileType       = 'msi'
  silentArgs     = "$($keys[0].PSChildName) /qn /norestart"
  validExitCodes = @(0, 1605, 1614, 1641, 3010)
}

Uninstall-ChocolateyPackage @packageArgs
