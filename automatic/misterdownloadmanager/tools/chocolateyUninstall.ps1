$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Mister Download Manager'
if ($keys.Count -eq 0) {
  Write-Warning 'Mister Download Manager is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'misterdownloadmanager' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $Matches[1]

# Mister Download Manager also opens magnet links and .torrent files for the current user, and the uninstaller leaves that behind
$classes = 'HKCU:\Software\Classes'
foreach ($name in 'magnet', 'MisterDownloadManager.Torrent') {
  $command = Get-Item -LiteralPath "$classes\$name\shell\open\command" -ErrorAction SilentlyContinue
  if ($command -and $command.GetValue('') -match '^"?(.+?\\misterdownloadmanager\.exe)' -and -not (Test-Path -LiteralPath $Matches[1])) {
    Remove-Item -LiteralPath "$classes\$name" -Recurse -Force
  }
}
$key = Get-Item -LiteralPath "$classes\.torrent" -ErrorAction SilentlyContinue
if ($key -and $key.GetValue('') -eq 'MisterDownloadManager.Torrent' -and -not (Test-Path -LiteralPath "$classes\MisterDownloadManager.Torrent")) {
  # Remove-ItemProperty can't remove a default value
  $writable = $key.OpenSubKey('', $true)
  $writable.DeleteValue('', $false)
  $writable.Close()
}
