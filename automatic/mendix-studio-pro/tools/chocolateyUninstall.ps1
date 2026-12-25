$ErrorActionPreference = 'Stop'

# Every version of Mendix Studio Pro installs next to the others, so only remove this package's version
$version = '11.18.0'
$key = Get-UninstallRegistryKey -SoftwareName 'Mendix*' | Where-Object { "$($_.DisplayName) $($_.DisplayVersion)" -match "(^|\s)$([regex]::Escape($version))(\D|$)" } | Select-Object -First 1
if (-not $key) {
  Write-Warning "Mendix Studio Pro $version is already uninstalled"
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'mendix-studio-pro' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -File $Matches[1] -ValidExitCodes @(0, 3010)
