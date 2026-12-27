$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Gopeed version *'
if ($keys.Count -eq 0) {
  Write-Warning 'Gopeed is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]
$folder = Split-Path $uninstaller

# The uninstaller can't remove the files of a running Gopeed
$running = Get-Process gopeed -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$folder\*" }
if ($running) {
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

Uninstall-ChocolateyPackage -PackageName 'gopeed' -FileType 'exe' -SilentArgs '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -ValidExitCodes @(0) -File $uninstaller

# Gopeed makes itself the app for these links and files when it runs, and the uninstaller leaves that behind
$classes = 'HKCU:\Software\Classes'
foreach ($name in 'gopeed', 'magnet', 'Gopeed_torrent') {
  $command = Get-Item -LiteralPath "$classes\$name\shell\open\command" -ErrorAction SilentlyContinue
  if ($command -and $command.GetValue('') -match '^"?(.+?\\gopeed\.exe)' -and -not (Test-Path -LiteralPath $Matches[1])) {
    Remove-Item -LiteralPath "$classes\$name" -Recurse -Force
  }
}
$key = Get-Item -LiteralPath "$classes\.torrent" -ErrorAction SilentlyContinue
if ($key -and $key.GetValue('') -eq 'Gopeed_torrent' -and -not (Test-Path -LiteralPath "$classes\Gopeed_torrent")) {
  # Remove-ItemProperty can't remove a default value
  $writable = $key.OpenSubKey('', $true)
  $writable.DeleteValue('', $false)
  $writable.Close()
}
