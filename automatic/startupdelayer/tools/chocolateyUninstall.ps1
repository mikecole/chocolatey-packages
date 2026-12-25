$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Startup Delayer*' | Where-Object { $_.PSChildName -eq 'StartupDelayer4' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Startup Delayer is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'startupdelayer' -FileType 'exe' -SilentArgs '--uninstall --silent' -File $Matches[1] -ValidExitCodes @(0)
