$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Meta Horizon Link' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Meta Horizon Link is already uninstalled'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }

# The uninstaller also returns 1 when it removed everything, so check the result instead
Uninstall-ChocolateyPackage -PackageName 'oculus-rift' -FileType 'exe' -SilentArgs '--unattended /uninstall' -File $Matches[1] -ValidExitCodes @(0, 1)
if (Get-UninstallRegistryKey -SoftwareName 'Meta Horizon Link') { throw 'The uninstaller closed without removing Meta Horizon Link' }
