$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Both zips are in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'filetool' -Destination $toolsDir -FileFullPath (Join-Path $toolsDir 'FileTool-1.0.0.814.zip') `
  -FileFullPath64 (Join-Path $toolsDir 'FileTool64-1.0.0.814.zip')
Remove-Item (Join-Path $toolsDir '*.zip') -Force -ErrorAction SilentlyContinue

# Don't let the command wait until the window is closed
$exe = Get-ChildItem $toolsDir -Filter 'FileTool*.exe' | Select-Object -First 1 -ExpandProperty FullName
Set-Content -Path "$exe.gui" -Value ''

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'FileTool.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
