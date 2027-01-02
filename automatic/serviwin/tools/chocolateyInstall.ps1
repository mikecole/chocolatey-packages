$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Both zips are in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'serviwin' -Destination $toolsDir `
  -FileFullPath (Join-Path $toolsDir 'serviwin.zip') -FileFullPath64 (Join-Path $toolsDir 'serviwin-x64.zip')
Remove-Item (Join-Path $toolsDir '*.zip') -Force -ErrorAction SilentlyContinue

# Don't let the serviwin command wait until the window is closed
$exe = Join-Path $toolsDir 'serviwin.exe'
Set-Content -Path "$exe.gui" -Value ''

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'ServiWin.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
