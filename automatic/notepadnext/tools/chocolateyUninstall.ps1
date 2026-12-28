$ErrorActionPreference = 'Stop'

[array] $keys = Get-UninstallRegistryKey -SoftwareName 'Notepad Next*'
if ($keys.Count -eq 0) {
  Write-Warning 'Notepad Next is already uninstalled'
  return
}
if ($keys.Count -gt 1) {
  Write-Warning "$($keys.Count) matching installs found; not uninstalling any of them: $($keys.DisplayName -join ', ')"
  return
}

if ($keys[0].UninstallString -notmatch '^"?(.+?\.exe)"?') { throw "Unexpected uninstall command: $($keys[0].UninstallString)" }
$uninstaller = $Matches[1]

# Closing the app could lose changes that aren't saved
if (Get-Process 'NotepadNext' -ErrorAction SilentlyContinue) { throw 'Notepad Next is running. Save your files, close Notepad Next and try again.' }

$scope = if ($keys[0].PSPath -match 'HKEY_CURRENT_USER') { '/currentuser' } else { '/allusers' }

# The uninstaller returns at once and carries on in the background, so wait until it has removed itself and its registry key
$key = $keys[0].PSPath
Uninstall-ChocolateyPackage -PackageName 'notepadnext' -FileType 'exe' -SilentArgs "$scope /S" -ValidExitCodes @(0) -File $uninstaller
for ($i = 0; $i -lt 180 -and ((Test-Path -LiteralPath $uninstaller) -or (Test-Path -LiteralPath $key)); $i++) { Start-Sleep -Seconds 1 }
if (Test-Path -LiteralPath $uninstaller) { throw "The Notepad Next uninstaller did not finish: $uninstaller is still there" }

# The installer saves there whether the app updates itself, and the uninstaller leaves it behind. The settings are somewhere else
if ($scope -eq '/allusers') { Remove-Item -LiteralPath 'HKLM:\SOFTWARE\NotepadNext' -Recurse -Force -ErrorAction SilentlyContinue }
