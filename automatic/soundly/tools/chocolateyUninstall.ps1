$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Soundly*'
if ($keys.Count -eq 0) {
  Write-Warning 'Soundly is already uninstalled, or another user installed it'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'soundly' -FileType 'exe' -SilentArgs '/S' -File $Matches[1] -ValidExitCodes @(0)
