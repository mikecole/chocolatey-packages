$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Gitify*'
if ($keys.Count -eq 0) {
  Write-Warning 'Gitify is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath
$scope = if ($key -match 'HKEY_CURRENT_USER') { '/currentuser' } else { '/allusers' }

# A running app keeps its files in use
$folder = Split-Path $uninstaller
$running = Get-Process Gitify -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Gitify.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller can carry on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'gitify' -FileType 'exe' -SilentArgs "/S $scope" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 120 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Gitify uninstaller did not finish: $uninstaller is still there" }

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item -LiteralPath "$env:LOCALAPPDATA\gitify-updater" -Recurse -Force -ErrorAction SilentlyContinue
