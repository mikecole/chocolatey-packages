$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Molotov' | Where-Object { $_.PSChildName -eq 'Molotov' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Molotov is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'molotov' -FileType 'exe' -SilentArgs '--uninstall -s' -File $Matches[1] -ValidExitCodes @(0)
