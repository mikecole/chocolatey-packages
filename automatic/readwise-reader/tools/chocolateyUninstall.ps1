$ErrorActionPreference = 'Stop'

# Other programs are called Reader too
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Reader' | Where-Object { $_.Publisher -match 'readwise' -or $_.InstallLocation -like "*$env:LOCALAPPDATA\Reader*" }
if ($keys.Count -eq 0) {
  Write-Warning 'Readwise Reader is already uninstalled'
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
  Write-Warning 'Closing Readwise Reader.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'readwise-reader' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
# It can carry on in the background, so wait until it has removed itself and its registry key
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Readwise Reader uninstaller did not finish: $uninstaller is still there" }
