$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'NEWTRAL R_Mouse Wireless*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'The NEWTRAL mouse app is already uninstalled'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'newtral3-wireless-righthanded' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -File $Matches[1] -ValidExitCodes @(0)
