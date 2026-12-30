$ErrorActionPreference = 'Stop'

# Kimi Code is another app, so match the whole name
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Kimi*' | Where-Object { $_.DisplayName -match '^Kimi( \d[\d.]*)?$' }
if ($keys.Count -eq 0) {
  Write-Warning 'Kimi is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath
$folder = Split-Path $uninstaller
$scope = if ($key -match 'HKEY_CURRENT_USER') { '/currentuser' } else { '/allusers' }

# A running app keeps its files in use
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Kimi.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and then its registry key
Uninstall-ChocolateyPackage -PackageName 'kimi' -FileType 'exe' -SilentArgs "$scope /S" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Kimi uninstaller did not finish: $uninstaller is still there" }

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item "$env:LOCALAPPDATA\kimi-desktop-updater" -Recurse -Force -ErrorAction SilentlyContinue
