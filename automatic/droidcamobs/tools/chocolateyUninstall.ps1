$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'DroidCam OBS Plugin*'
if ($keys.Count -eq 0) {
  Write-Warning 'DroidCam OBS is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
if (-not (Test-Path -LiteralPath $uninstaller)) {
  Write-Warning "DroidCam OBS is already removed: $uninstaller is missing"
  return
}

# OBS Studio locks the plugin's files. Closing it could end a stream or a recording, so leave that to the user.
if (Get-Process 'obs64' -ErrorAction SilentlyContinue) { throw 'OBS Studio is running. Close it and try again.' }

# The uninstaller copies itself to the temp folder, returns at once and carries on in the background,
# so wait until it has removed itself
Uninstall-ChocolateyPackage -PackageName 'droidcamobs' -FileType 'exe' -SilentArgs '/S' `
  -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The DroidCam OBS uninstaller did not finish: $uninstaller is still there" }
