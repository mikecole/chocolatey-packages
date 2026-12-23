$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Both zips are in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'quicktextpaste' -Destination $toolsDir `
  -FileFullPath (Join-Path $toolsDir 'QuickTextPaste.zip') -FileFullPath64 (Join-Path $toolsDir 'QuickTextPaste_x64.zip')
Remove-Item (Join-Path $toolsDir '*.zip') -Force -ErrorAction SilentlyContinue

# A tray app: no shim, just a Start menu shortcut
[array] $exe = Get-ChildItem $toolsDir -Filter 'QuickTextPaste*.exe'
if ($exe.Count -ne 1) { throw "Expected one QuickTextPaste program in the zip, but found $($exe.Count)" }
New-Item "$($exe[0].FullName).ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'QuickTextPaste.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe[0].FullName -WorkingDirectory $toolsDir
