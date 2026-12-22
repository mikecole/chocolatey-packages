$ErrorActionPreference = 'Stop'

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Gerbv.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }

# Chocolatey's automatic uninstaller doesn't recognise this uninstaller as silent, and skips it
[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Gerbv*'
if ($keys.Count -eq 0) {
  Write-Warning 'Gerbv is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

$uninstaller = $keys[0].UninstallString.Trim('"')
$installDir = Split-Path -Parent $uninstaller

# _?= makes the NSIS uninstaller run in place, so this waits for it to finish. It must come last,
# unquoted. The uninstaller then can't delete itself, so remove it and the emptied folder here.
Uninstall-ChocolateyPackage -PackageName 'gerbv' -FileType 'exe' -SilentArgs "/S _?=$installDir" `
  -ValidExitCodes @(0) -File $uninstaller
Remove-Item $uninstaller -Force -ErrorAction SilentlyContinue
if ((Test-Path $installDir) -and -not (Get-ChildItem $installDir -Force)) { Remove-Item $installDir -Force }
