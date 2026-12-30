$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Appium Inspector *'
if ($keys.Count -eq 0) {
  Write-Warning 'Appium Inspector is already uninstalled'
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

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'appium-inspector' -FileType 'exe' -SilentArgs "/S $scope" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Appium Inspector uninstaller did not finish: $uninstaller is still there" }

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item -LiteralPath "$env:LOCALAPPDATA\appium-inspector-updater" -Recurse -Force -ErrorAction SilentlyContinue

# After an update, the uninstaller leaves this file type pointing to the app that is gone
$classes = if ($scope -eq '/currentuser') { 'HKCU:\Software\Classes' } else { 'HKLM:\Software\Classes' }
$type = Get-Item -LiteralPath "$classes\.appiumsession" -ErrorAction SilentlyContinue
if ($type -and $type.GetValue('') -eq 'Appium Session' -and -not (Test-Path -LiteralPath "$classes\Appium Session")) {
  # Remove-ItemProperty can't remove a default value
  $writable = $type.OpenSubKey('', $true)
  $writable.DeleteValue('', $false)
  $writable.DeleteValue('Appium Session_backup', $false)
  $writable.Close()
}
