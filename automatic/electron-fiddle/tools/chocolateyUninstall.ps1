$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Electron Fiddle'
if ($keys.Count -eq 0) {
  Write-Warning 'Electron Fiddle is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# A running app keeps its files in use
$folder = Split-Path $uninstaller
$running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Electron Fiddle.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'electron-fiddle' -FileType 'exe' -SilentArgs '--uninstall -s' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $key); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $key) { throw 'The Electron Fiddle uninstaller did not finish' }

# The uninstaller leaves itself and a few files behind
for ($i = 0; $i -lt 15 -and (Test-Path -LiteralPath $folder); $i++) {
  Remove-Item -LiteralPath $folder -Recurse -Force -ErrorAction SilentlyContinue
  if (Test-Path -LiteralPath $folder) { Start-Sleep -Seconds 1 }
}
if (Test-Path -LiteralPath $folder) { Write-Warning "Some files could not be removed: $folder" }

# The app adds a link type for the current user when it starts, and the uninstaller leaves it behind
$link = 'HKCU:\Software\Classes\electron-fiddle'
$command = "$((Get-ItemProperty -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue).'(default)')"
if ($command -match '^"?(.+?\.exe)"?' -and -not (Test-Path -LiteralPath $Matches[1])) { Remove-Item -LiteralPath $link -Recurse -Force }
