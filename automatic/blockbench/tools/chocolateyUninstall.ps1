$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Blockbench*'
if ($keys.Count -eq 0) {
  Write-Warning 'Blockbench is already uninstalled'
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
Uninstall-ChocolateyPackage -PackageName 'blockbench' -FileType 'exe' -SilentArgs "$scope /S" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Blockbench uninstaller did not finish: $uninstaller is still there" }
Start-Sleep -Seconds 2

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item "$env:LOCALAPPDATA\Blockbench-updater" -Recurse -Force -ErrorAction SilentlyContinue

# After an update, the uninstaller leaves these file types pointing to the app that is gone
$classes = if ($scope -eq '/currentuser') { 'HKCU:\Software\Classes' } else { 'HKLM:\Software\Classes' }
$types = @{ '.bbmodel' = 'Blockbench Project'; '.json' = 'JSON Model' }
foreach ($extension in $types.Keys) {
  $type = $types[$extension]
  $key = Get-Item -LiteralPath "$classes\$extension" -ErrorAction SilentlyContinue
  if ($key -and $key.GetValue('') -eq $type -and -not (Test-Path -LiteralPath "$classes\$type")) {
    # Remove-ItemProperty can't remove a default value
    $writable = $key.OpenSubKey('', $true)
    $writable.DeleteValue('', $false)
    $writable.DeleteValue("$($type)_backup", $false)
    $writable.Close()
  }
}
