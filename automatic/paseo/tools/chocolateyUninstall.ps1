$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Paseo*'
if ($keys.Count -eq 0) {
  Write-Warning 'Paseo is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# The app starts a second program in the background, which would keep its files in use
$folder = Split-Path $uninstaller
$running = Get-Process Paseo -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Paseo.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'paseo' -FileType 'exe' -SilentArgs '/currentuser /S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Paseo uninstaller did not finish: $uninstaller is still there" }

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item -LiteralPath "$env:LOCALAPPDATA\@getpaseodesktop-updater" -Recurse -Force -ErrorAction SilentlyContinue

# Paseo opens paseo: links, and the uninstaller leaves them pointing to it
$link = 'HKCU:\Software\Classes\paseo'
$command = Get-Item -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue
if ($command -and $command.GetValue('') -match '^"?(.+?\\Paseo\.exe)' -and -not (Test-Path -LiteralPath $Matches[1])) {
  Remove-Item -LiteralPath $link -Recurse -Force
}
