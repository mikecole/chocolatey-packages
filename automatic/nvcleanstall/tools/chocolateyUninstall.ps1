$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'NVCleanstall*'
if ($keys.Count -eq 0) {
  Write-Warning 'NVCleanstall is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$file = $keys[0].UninstallString -replace '^"([^"]+)".*$', '$1'
Uninstall-ChocolateyPackage -PackageName 'nvcleanstall' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $file
