$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Wand' | Where-Object { $_.Publisher -eq 'WeMod' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'WeMod is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'wemod' -FileType 'exe' -SilentArgs '--uninstall -s' -File $Matches[1] -ValidExitCodes @(0)
