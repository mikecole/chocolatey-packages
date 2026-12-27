$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Rnote*'
if ($keys.Count -eq 0) {
  Write-Warning 'Rnote is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]

# Closing Rnote could lose notes that aren't saved
if (Get-Process 'rnote' -ErrorAction SilentlyContinue) { throw 'Rnote is running. Save your notes, close Rnote and try again.' }

Uninstall-ChocolateyPackage -PackageName 'rnote' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $uninstaller
