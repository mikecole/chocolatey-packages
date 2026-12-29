# Removes the installed Fincept Terminal and keeps the user's data. The install script uses it too, for upgrades.
$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'com.fincept.terminal.community'
if ($keys.Count -eq 0) {
  Write-Warning 'Fincept Terminal is already uninstalled'
  return
}
if ($keys.Count -gt 1) { throw "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')" }

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1] -replace '/', '\'
$key = $keys[0].PSPath

$folder = Split-Path $uninstaller
$running = Get-Process | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  Write-Warning 'Closing Fincept Terminal.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller removes itself in the background, so wait until it and its registry key are gone
Uninstall-ChocolateyPackage -PackageName 'finceptterminal' -FileType 'exe' -SilentArgs 'purge --confirm-command --default-answer' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Fincept Terminal uninstaller did not finish: $uninstaller is still there" }
