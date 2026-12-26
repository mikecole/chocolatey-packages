$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Discord PTB*' | Where-Object { $_.PSChildName -eq 'DiscordPTB' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Discord PTB is already uninstalled, or another user installed it'
  return
}

# This doesn't close the normal version of Discord, whose process is called Discord
Get-Process DiscordPTB -ErrorAction SilentlyContinue | Stop-Process -Force

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'discord-ptb' -FileType 'exe' -SilentArgs '--uninstall -s' -File $Matches[1] -ValidExitCodes @(0)

# The app adds this shortcut itself when it starts, and the uninstaller only removes the one in Discord Inc
$shortcut = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Discord PTB.lnk'
if (Test-Path $shortcut) { Remove-Item $shortcut -Force }
