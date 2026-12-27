$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'STranslate'
if ($keys.Count -eq 0) {
  Write-Warning 'STranslate is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
Uninstall-ChocolateyPackage -PackageName 'stranslate' -FileType 'exe' -SilentArgs '--uninstall --silent' -ValidExitCodes @(0) -File $uninstaller
