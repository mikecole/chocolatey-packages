$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Actual [0-9]*'
if ($keys.Count -eq 0) {
  Write-Warning 'Actual Budget is already uninstalled'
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
Uninstall-ChocolateyPackage -PackageName 'actual-budget' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Actual Budget uninstaller did not finish: $uninstaller is still there" }
