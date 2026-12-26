$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Marvin *' | Where-Object { $_.UninstallString -match '\\Uninstall Marvin\.exe' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Amazing Marvin is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'amazingmarvin' -FileType 'exe' -SilentArgs '/currentuser /S' -File $Matches[1] -ValidExitCodes @(0)
