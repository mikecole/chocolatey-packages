$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'iExplorer 5*' | Where-Object { $_.UninstallString -match '\\uninstall\.exe' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'iExplorer is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'iexplorer' -FileType 'exe' -SilentArgs '/S' -File $Matches[1] -ValidExitCodes @(0)
