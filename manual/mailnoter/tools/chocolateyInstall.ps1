$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The zip is in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'mailnoter' -Destination $toolsDir -FileFullPath (Join-Path $toolsDir 'MailNoter-1.0.1.zip')
Remove-Item (Join-Path $toolsDir '*.zip') -Force -ErrorAction SilentlyContinue

# Don't let the command wait until the window is closed
$exe = Join-Path $toolsDir 'MailNoter.exe'
Set-Content -Path "$exe.gui" -Value ''

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'MailNoter.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
