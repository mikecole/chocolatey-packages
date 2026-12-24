$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Sejda PDF Desktop'
if ($keys.Count -eq 0) {
  Write-Warning 'Sejda PDF Desktop is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$packageArgs = @{
  packageName    = 'sejdapdfeditor'
  fileType       = 'msi'
  silentArgs     = "$($keys[0].PSChildName) /qn /norestart"
  validExitCodes = @(0, 1605, 1614, 1641, 3010)
}

Uninstall-ChocolateyPackage @packageArgs
