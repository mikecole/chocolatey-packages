$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'XCP-ng Center*'
if (-not $keys) {
  Write-Warning 'XCP-ng Center is already uninstalled'
  return
}

foreach ($key in $keys) {
  Uninstall-ChocolateyPackage -PackageName 'xcp-ng-center' -FileType 'msi' -SilentArgs "$($key.PSChildName) /qn /norestart" -File '' -ValidExitCodes @(0, 1605, 1614, 1641, 3010)
}
