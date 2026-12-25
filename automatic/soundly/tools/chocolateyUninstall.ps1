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

# Soundly's uninstaller leaves its two plugins and its entry in the list of apps behind
$uninstaller = $Matches[1]
$folder = Split-Path -Parent $uninstaller
for ($i = 0; $i -lt 15 -and (Test-Path $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (-not (Test-Path $uninstaller)) {
  foreach ($file in 'plugins\PlaceIt.vst3', 'plugins\ShapeIt.vst3') {
    Remove-Item (Join-Path $folder $file) -Force -ErrorAction SilentlyContinue
  }
  foreach ($empty in (Join-Path $folder 'plugins'), $folder) {
    if ((Test-Path $empty) -and -not (Get-ChildItem $empty -Force)) { Remove-Item $empty -Force }
  }
  if (Test-Path $keys[0].PSPath) { Remove-Item $keys[0].PSPath -Recurse -Force }
}
