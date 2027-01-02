$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Granola*'
if ($keys.Count -eq 0) {
  Write-Warning 'Granola is already uninstalled'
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
  Write-Warning 'Closing Granola.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'granola' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
# It can carry on in the background, so wait until it has removed itself and its registry key
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Granola uninstaller did not finish: $uninstaller is still there" }
Start-Sleep -Seconds 2

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item "$env:LOCALAPPDATA\@granoladesktop-updater" -Recurse -Force -ErrorAction SilentlyContinue

# It also leaves the startup entry and the link type of the app that is gone
$run = Get-Item -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue
if ($run -and "$($run.GetValue('com.granola.app'))" -like "*$folder\*") { Remove-ItemProperty -LiteralPath $run.PSPath -Name 'com.granola.app' -Force }
$link = 'HKCU:\Software\Classes\granola'
$command = Get-Item -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue
if ($command -and "$($command.GetValue(''))" -like "*$folder\*") { Remove-Item -LiteralPath $link -Recurse -Force }
