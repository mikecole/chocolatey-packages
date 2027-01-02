$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'ObinsKit*'
if ($keys.Count -eq 0) {
  Write-Warning 'ObinsKit is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$scope = if ($keys[0].PSPath -match 'HKEY_CURRENT_USER') { '/currentuser' } else { '/allusers' }

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and then its registry key
$key = $keys[0].PSPath
Uninstall-ChocolateyPackage -PackageName 'obinskit' -FileType 'exe' -SilentArgs "$scope /S" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The ObinsKit uninstaller did not finish: $uninstaller is still there" }

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item "$env:LOCALAPPDATA\obinskit-updater" -Recurse -Force -ErrorAction SilentlyContinue

# It can also leave its own folder behind, empty
$folder = Split-Path -Parent $uninstaller
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) {
  Remove-Item -LiteralPath $folder -Force -ErrorAction SilentlyContinue
}
