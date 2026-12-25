$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Loom*' | Where-Object { $_.UninstallString -match '\\Uninstall Loom\.exe' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Loom is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'loom-desktop' -FileType 'exe' -SilentArgs '/currentuser /S' -File $Matches[1] -ValidExitCodes @(0)
