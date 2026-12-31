$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Windows 11 and Windows Server 2025 have a new Win+X menu, which the program can't change
$build = [int] (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuildNumber
if ($build -ge 22000) {
  throw 'Win+X Menu Editor does not work on Windows 11 or Windows Server 2025. It needs Windows 8, 8.1 or 10, or Windows Server 2012 to 2022.'
}
if ($build -lt 9200) { throw 'Win+X Menu Editor needs Windows 8 or later. Older versions of Windows have no Win+X menu.' }

# The zip is in the package: see VERIFICATION.txt
$zip = Join-Path $toolsDir 'WinXMenuEditorRelease.zip'
Get-ChocolateyUnzip -PackageName 'win-x-menu-editor' -FileFullPath $zip -Destination $toolsDir
Remove-Item $zip -Force -ErrorAction SilentlyContinue

# A windowed program: no command, just a Start menu shortcut
$exe = Join-Path $toolsDir 'WinXEditor.exe'
if (-not (Test-Path $exe)) { throw 'WinXEditor.exe was not in the zip' }
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Win+X Menu Editor.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
