$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Vesktop *'
if ($keys.Count -eq 0) {
  Write-Warning 'Vesktop is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
$key = $keys[0].PSPath
Uninstall-ChocolateyPackage -PackageName 'vesktop' -FileType 'exe' -SilentArgs '/S /currentuser' -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Vesktop uninstaller did not finish: $uninstaller is still there" }
Start-Sleep -Seconds 2

# The installer keeps a copy of itself there for updates, and the uninstaller leaves it behind
Remove-Item "$env:LOCALAPPDATA\vesktop-updater" -Recurse -Force -ErrorAction SilentlyContinue

# The installer also writes its folder to these keys, although it installs for the current user only
$id = Split-Path $key -Leaf
if ($id -match '^[0-9a-f-]{36}$' -and -not (Test-Path -LiteralPath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$id")) {
  Remove-Item -LiteralPath "HKLM:\SOFTWARE\$id", "HKLM:\SOFTWARE\WOW6432Node\$id" -Recurse -Force -ErrorAction SilentlyContinue
}

# Vesktop makes itself the app for discord: links when it runs, and the uninstaller leaves that behind
$link = 'HKCU:\Software\Classes\discord'
$command = Get-Item -LiteralPath "$link\shell\open\command" -ErrorAction SilentlyContinue
if ($command -and $command.GetValue('') -match '^"?(.+?\\vesktop\.exe)' -and -not (Test-Path -LiteralPath $Matches[1])) {
  Remove-Item -LiteralPath $link -Recurse -Force
}
