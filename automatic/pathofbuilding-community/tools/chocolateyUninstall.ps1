$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Path of Building Community'
if ($keys.Count -eq 0) {
  Write-Warning 'Path of Building Community is already uninstalled'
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
  Write-Warning 'Closing Path of Building Community.'
  $running | Stop-Process -Force -ErrorAction SilentlyContinue
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

# The uninstaller can carry on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'pathofbuilding-community' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 120 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Path of Building Community uninstaller did not finish: $uninstaller is still there" }
