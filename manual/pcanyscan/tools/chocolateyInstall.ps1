$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
. (Join-Path $toolsDir 'helpers.ps1')

# The zip is in the package: see VERIFICATION.txt
Get-ChocolateyUnzip -PackageName 'pcanyscan' -Destination $toolsDir -FileFullPath (Join-Path $toolsDir 'pcanyscan.zip')
Remove-Item (Join-Path $toolsDir '*.zip') -Force -ErrorAction SilentlyContinue

$registered = Get-RegisteredOcx
if (-not $registered -or -not (Test-Path $registered)) {
  Start-ChocolateyProcessAsAdmin -ExeToRun $regsvr32 -Statements "/s `"$ocx`"" | Out-Null
}

# Windows has its own regsvr32, so don't make a command for the old copy in the zip
Set-Content -Path (Join-Path $toolsDir 'regsvr32.exe.ignore') -Value ''
# Older versions of this package did make one
Uninstall-BinFile -Name 'regsvr32' -Path (Join-Path $toolsDir 'regsvr32.exe')
# Don't let the command wait until the window is closed
$exe = Join-Path $toolsDir 'pcanyscan.exe'
Set-Content -Path "$exe.gui" -Value ''

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'pcANYWHERE Hosts Scanner.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
