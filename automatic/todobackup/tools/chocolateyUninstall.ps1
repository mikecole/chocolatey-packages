$ErrorActionPreference = 'Stop'

. "$PSScriptRoot\helpers.ps1"

$key = Get-UninstallRegistryKey -SoftwareName 'EaseUS Todo Backup*' |
  Where-Object { $_.PSChildName -eq 'EaseUS Todo Backup_is1' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'EaseUS Todo Backup is already uninstalled'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Stop-TodoBackup
Uninstall-ChocolateyPackage -PackageName 'todobackup' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -File $Matches[1] -ValidExitCodes @(0, 3010)
