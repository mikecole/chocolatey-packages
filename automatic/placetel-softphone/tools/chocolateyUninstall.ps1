$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Placetel Softphone*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Placetel Softphone is already uninstalled'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'placetel-softphone' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -File $Matches[1] -ValidExitCodes @(0)
