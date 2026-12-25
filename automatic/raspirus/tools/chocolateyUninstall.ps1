$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Raspirus*'
if (-not $keys) {
  Write-Warning 'Raspirus is already uninstalled'
  return
}

foreach ($key in $keys) {
  Uninstall-ChocolateyPackage -PackageName 'raspirus' -FileType 'msi' -SilentArgs "$($key.PSChildName) /qn /norestart" -File '' -ValidExitCodes @(0, 1605, 1614, 1641, 3010)
}
