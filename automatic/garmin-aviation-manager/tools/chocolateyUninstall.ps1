$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Garmin Aviation Database Manager' | Where-Object { $_.QuietUninstallString }
if ($keys.Count -eq 0) {
  Write-Warning 'Garmin Aviation Database Manager is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].QuietUninstallString -notmatch '^"(.+?\.exe)"') { throw "Unexpected uninstall command: $($keys[0].QuietUninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'garmin-aviation-manager' -FileType 'exe' -SilentArgs '/uninstall /quiet /norestart' -ValidExitCodes @(0, 3010, 1641) -File $Matches[1]
