$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'OpenChamber *'
if ($keys.Count -eq 0) {
  Write-Warning 'OpenChamber is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# The app has several programs that keep running in the background, which would keep its files in use
$folder = Split-Path $uninstaller
$running = Get-Process Open* -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing OpenChamber.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'openchamber' -FileType 'exe' -SilentArgs '/currentuser /S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The OpenChamber uninstaller did not finish: $uninstaller is still there" }

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item -LiteralPath "$env:LOCALAPPDATA\@openchamberelectron-updater" -Recurse -Force -ErrorAction SilentlyContinue

# OpenChamber opens openchamber: links, and the uninstaller can leave them pointing to it
$link = 'HKCU:\Software\Classes\openchamber'
$command = Get-Item -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue
if ($command -and $command.GetValue('') -match '^"?(.+?\\OpenChamber\.exe)' -and -not (Test-Path -LiteralPath $Matches[1])) {
  Remove-Item -LiteralPath $link -Recurse -Force
}
