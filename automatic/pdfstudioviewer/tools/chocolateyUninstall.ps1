$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'PDF Studio Viewer*'
if ($keys.Count -eq 0) {
  Write-Warning 'PDF Studio Viewer is already uninstalled, or another user installed it'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'pdfstudioviewer' -FileType 'exe' -SilentArgs '-q' -File $Matches[1] -ValidExitCodes @(0)
