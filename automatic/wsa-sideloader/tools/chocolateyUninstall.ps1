$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'WSA Sideloader*'
if ($keys.Count -eq 0) {
  Write-Warning 'WSA Sideloader is already uninstalled'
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

# The app and its copy of adb keep their files in use
$running = Get-Process WSASideloader, adb -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing WSA Sideloader.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller can carry on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'wsa-sideloader' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 60 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The WSA Sideloader uninstaller did not finish: $uninstaller is still there" }

# The uninstaller leaves the list of file types that the app opens, and empty keys for them
if (-not (Test-Path -LiteralPath "$folder\WSASideloader.exe")) {
  $classes = if ($key -match 'HKEY_CURRENT_USER') { 'HKCU:\Software\Classes' } else { 'HKLM:\Software\Classes' }
  Remove-Item -LiteralPath "$classes\Applications\WSASideloader.exe" -Recurse -Force -ErrorAction SilentlyContinue
  foreach ($extension in '.apk', '.xapk', '.apkm', '.apks') {
    foreach ($path in "$classes\$extension\OpenWithProgids", "$classes\$extension") {
      $entry = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
      if ($entry -and $entry.ValueCount -eq 0 -and $entry.SubKeyCount -eq 0) { Remove-Item -LiteralPath $path -Force }
    }
  }
}
