$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Qsynth*'
if ($keys.Count -eq 0) {
  Write-Warning 'Qsynth is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$installDir = Split-Path -Parent $uninstaller

# _?= makes the NSIS uninstaller run in place, so this waits for it to finish. It must come last,
# unquoted. The uninstaller then can't delete itself, so remove it and the emptied folder here.
Uninstall-ChocolateyPackage -PackageName 'qsynth' -FileType 'exe' -SilentArgs "/S _?=$installDir" `
  -ValidExitCodes @(0) -File $uninstaller
Remove-Item -LiteralPath $uninstaller -Force -ErrorAction SilentlyContinue
# The uninstaller forgets one of the Qt files it installed
Get-ChildItem -LiteralPath $installDir -Recurse -Filter 'qmodernwindowsstyle.dll' -ErrorAction SilentlyContinue | Remove-Item -Force
if ((Test-Path -LiteralPath $installDir) -and -not (Get-ChildItem -LiteralPath $installDir -Recurse -Force -File)) {
  Remove-Item -LiteralPath $installDir -Recurse -Force
}
