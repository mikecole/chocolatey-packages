$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'MediaHuman Lyrics Finder*'
if ($keys.Count -eq 0) {
  Write-Warning 'MediaHuman Lyrics Finder is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
Stop-LyricsFinder
Uninstall-ChocolateyPackage -PackageName 'lyricsfinder' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $Matches[1]
