$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'Molotov' | Where-Object { $_.PSChildName -eq 'Molotov' } | Select-Object -First 1
if (-not $key) {
  Write-Warning 'Molotov is already uninstalled, or another user installed it'
  return
}

if ($key.UninstallString -notmatch '^"?(.+?\.exe)"?(\s|$)') { throw "Unexpected uninstall command: $($key.UninstallString)" }
Uninstall-ChocolateyPackage -PackageName 'molotov' -FileType 'exe' -SilentArgs '--uninstall -s' -File $Matches[1] -ValidExitCodes @(0)

# The Start menu shortcut of version 4.4.4, which the uninstallers of newer versions leave behind
$oldFolder = Join-Path ([Environment]::GetFolderPath('Programs')) 'Molotov'
$oldShortcut = Join-Path $oldFolder 'Molotov.lnk'
if (Test-Path $oldShortcut) {
  Remove-Item $oldShortcut -Force
  if (-not (Get-ChildItem $oldFolder -Force)) { Remove-Item $oldFolder -Force }
}

# The app registers molotov: links when it starts, and its uninstaller leaves them behind
$link = 'HKCU:\Software\Classes\molotov'
$command = (Get-ItemProperty "$link\shell\open\command" -ErrorAction SilentlyContinue).'(default)'
if ($command -like '*\Molotov\*Molotov.exe*') { Remove-Item $link -Recurse -Force }
