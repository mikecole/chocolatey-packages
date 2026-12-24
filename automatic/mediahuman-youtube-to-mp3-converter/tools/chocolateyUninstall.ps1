$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'MediaHuman YouTube to MP3 Converter*'
if ($keys.Count -eq 0) {
  Write-Warning 'MediaHuman YouTube to MP3 Converter is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
Stop-YouTubeToMP3
Uninstall-ChocolateyPackage -PackageName 'mediahuman-youtube-to-mp3-converter' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $Matches[1]
