$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Restream Chat*' | Where-Object { $_.UninstallString -match '\\Uninstall Restream Chat\.exe' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Restream Chat is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'restream-chat' -FileType 'exe' -SilentArgs '/currentuser /S' -File $Matches[1] -ValidExitCodes @(0)
