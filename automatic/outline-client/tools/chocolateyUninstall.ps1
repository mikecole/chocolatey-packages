$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Outline *' | Where-Object { $_.DisplayName -match '^Outline \d' }
if ($keys.Count -eq 0) {
  Write-Warning 'Outline Client is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

# UninstallString: "C:\...\Uninstall Outline.exe" /allusers
if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$installDir = Split-Path -Parent $uninstaller

# This uninstaller fails (exit code -1) when run in place with _?=, so let it copy itself to the temp folder
# as usual. It then returns at once and carries on in the background, so wait until it has removed itself.
Uninstall-ChocolateyPackage -PackageName 'outline-client' -FileType 'exe' -SilentArgs '/allusers /S' `
  -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 120 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "Outline's uninstaller did not finish: $uninstaller is still there" }

if ((Test-Path -LiteralPath $installDir) -and -not (Get-ChildItem -LiteralPath $installDir -Recurse -Force -File)) {
  Remove-Item -LiteralPath $installDir -Recurse -Force
}
