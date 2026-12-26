$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Comfy *' | Where-Object { $_.Publisher -like 'Comfy Org*' }
if ($keys.Count -eq 0) {
  Write-Warning 'Comfy Desktop is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself.
# In silent mode it keeps the ComfyUI versions, models and images.
Uninstall-ChocolateyPackage -PackageName 'comfyui-desktop' -FileType 'exe' -SilentArgs '/currentuser /S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Comfy Desktop uninstaller did not finish: $uninstaller is still there" }
