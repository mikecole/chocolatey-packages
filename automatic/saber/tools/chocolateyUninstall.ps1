$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Saber*'
if ($keys.Count -eq 0) {
  Write-Warning 'Saber is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# The uninstaller can't remove files that are in use
$folder = Split-Path $uninstaller
$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Saber.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'saber' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-' -ValidExitCodes @(0) -File $uninstaller
# It can carry on in the background, so wait until it has removed itself and its registry key
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Saber uninstaller did not finish: $uninstaller is still there" }

# The uninstaller leaves these entries for its file types behind
$classes = if ($key -match 'HKEY_CURRENT_USER') { 'HKCU:\Software\Classes' } else { 'HKLM:\Software\Classes' }
Remove-Item -LiteralPath "$classes\Applications\saber.exe" -Recurse -Force -ErrorAction SilentlyContinue
foreach ($extension in '.sba', '.sbn', '.sbn2') {
  # Only if nothing else uses them
  foreach ($path in "$classes\$extension\OpenWithProgids", "$classes\$extension") {
    $item = Get-Item -LiteralPath $path -ErrorAction SilentlyContinue
    if ($item -and $item.ValueCount -eq 0 -and $item.SubKeyCount -eq 0) { Remove-Item -LiteralPath $path -Force }
  }
}
