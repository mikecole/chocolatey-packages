$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Seelen UI'
if ($keys.Count -eq 0) {
  Write-Warning 'Seelen UI is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
$key = $keys[0].PSPath
Uninstall-ChocolateyPackage -PackageName 'seelen-ui' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Seelen UI uninstaller did not finish: $uninstaller is still there" }
Start-Sleep -Seconds 2

# The uninstaller leaves this file type pointing to the app that is gone
$classes = 'HKLM:\Software\Classes'
$key = Get-Item -LiteralPath "$classes\.slu" -ErrorAction SilentlyContinue
if ($key -and $key.GetValue('') -eq 'seelen-ui.file' -and -not (Test-Path -LiteralPath "$classes\seelen-ui.file")) {
  # Remove-ItemProperty can't remove a default value
  $writable = $key.OpenSubKey('', $true)
  $writable.DeleteValue('', $false)
  $writable.DeleteValue('seelen-ui.file_backup', $false)
  $writable.Close()
}

# It also leaves empty folders
$parent = Split-Path (Split-Path $uninstaller)
if ((Split-Path $parent -Leaf) -eq 'Seelen' -and (Test-Path -LiteralPath $parent) -and -not (Get-ChildItem -LiteralPath $parent -Recurse -Force | Where-Object { -not $_.PSIsContainer })) {
  Remove-Item -LiteralPath $parent -Recurse -Force
}
