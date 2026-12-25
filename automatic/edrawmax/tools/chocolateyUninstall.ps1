$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName '*EdrawMax*'
if ($keys.Count -eq 0) {
  Write-Warning 'EdrawMax is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# The normal uninstall command can ask why you're uninstalling, so use the quiet one
if ($keys[0].QuietUninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].QuietUninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'edrawmax' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $Matches[1]
