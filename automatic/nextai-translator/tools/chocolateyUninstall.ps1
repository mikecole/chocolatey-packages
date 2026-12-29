$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'NextAI Translator'
if ($keys.Count -eq 0) {
  Write-Warning 'NextAI Translator is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$key = $keys[0].PSPath

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
Uninstall-ChocolateyPackage -PackageName 'nextai-translator' -FileType 'exe' -SilentArgs '/S' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The NextAI Translator uninstaller did not finish: $uninstaller is still there" }
