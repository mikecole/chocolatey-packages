$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Xiph.Org Open Codecs*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Open Codecs is already uninstalled'
  return
}

# The uninstaller starts a copy of itself and returns at once, so wait until the program is gone
$uninstaller = $key.UninstallString.Trim('"')
Uninstall-ChocolateyPackage -PackageName 'opencodecs' -FileType 'exe' -SilentArgs '/S' -File $uninstaller -ValidExitCodes @(0)
for ($i = 0; $i -lt 60 -and (Test-Path -LiteralPath $uninstaller); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw 'The uninstaller of Open Codecs did not finish. Close your media players and try again.' }
