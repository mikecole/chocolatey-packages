$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Anonine VPN*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Anonine VPN is already uninstalled'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'anonine-vpn' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -File $Matches[1] -ValidExitCodes @(0, 3010)
