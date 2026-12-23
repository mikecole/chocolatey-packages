$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Companion*' | Where-Object { $_.Publisher -like 'Bitfocus*' }
if ($keys.Count -eq 0) {
  Write-Warning 'Companion is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$keyPath = $keys[0].PSPath

Uninstall-ChocolateyPackage -PackageName 'bitfocus-companion' -FileType 'exe' -SilentArgs '/allusers /S' -ValidExitCodes @(0) -File $uninstaller

# The uninstaller copies itself to the temp folder, returns at once and carries on in the background,
# so wait until it has removed itself
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $keyPath)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Companion uninstaller did not finish: $uninstaller is still there" }

# It leaves its own folder behind, so remove that if it holds no files
$folder = Split-Path -Parent $uninstaller
if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Recurse -File -Force)) {
  Remove-Item -LiteralPath $folder -Recurse -Force
}
