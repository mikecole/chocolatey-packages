$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Medal'
if ($keys.Count -eq 0) {
  Write-Warning 'Medal is already uninstalled, or another user installed it'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# The uninstall command is: "...\Medal\Update.exe" --uninstall
if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?\s+--uninstall') {
  throw "Unexpected uninstall command: $($keys[0].UninstallString)"
}
Uninstall-ChocolateyPackage -PackageName 'medal.tv' -FileType 'exe' -SilentArgs '--uninstall --silent' `
  -File $Matches[1] -ValidExitCodes @(0)
