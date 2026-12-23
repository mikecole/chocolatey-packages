$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Strategr*'
if ($keys.Count -eq 0) {
  Write-Warning 'Strategr is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$uninstaller = $keys[0].UninstallString.Trim('"')
$installDir = Split-Path -Parent $uninstaller

Uninstall-ChocolateyPackage -PackageName 'strategr' -FileType 'exe' `
  -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $uninstaller

# The uninstaller can leave its emptied install folder behind, so remove it here.
# The uninstaller deletes its own exe just after it exits, so wait for that first.
for ($i = 0; $i -lt 20 -and (Test-Path $uninstaller); $i++) { Start-Sleep -Milliseconds 500 }
if ((Test-Path $installDir) -and -not (Get-ChildItem $installDir -Force)) { Remove-Item $installDir -Force }
