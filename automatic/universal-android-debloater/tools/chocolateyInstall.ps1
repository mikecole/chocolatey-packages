$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$exe = Join-Path $toolsDir 'uad-ng.exe'

$packageArgs = @{
  packageName    = 'universal-android-debloater'
  fileFullPath   = $exe
  url64bit       = 'https://github.com/Universal-Debloater-Alliance/universal-android-debloater-next-generation/releases/download/v1.3.1/uad-ng-windows.exe'
  checksum64     = 'fd0a0cf3fa9b3b1c3b0bac8f93c4a6f79b7e53b2860fc6bb1dfc5a75cd3afb67'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs

# A GUI app: no shim, just a Start menu shortcut
New-Item "$exe.ignore" -Type File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'UAD-ng.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir

# UAD-ng runs `adb devices` and waits for its output. Through Chocolatey's adb shim, the adb server
# that this first call starts keeps the shim's output pipe open, so UAD-ng hangs and reports
# "ADB is not installed". An App Paths entry puts the adb package's own folder at the front of
# UAD-ng's PATH when it's started from the shell (Start menu shortcut), so it finds the real adb.exe.
$adb = Get-ChildItem (Join-Path $env:ChocolateyInstall 'lib\adb') -Filter 'adb.exe' -Recurse -ErrorAction SilentlyContinue |
  Select-Object -First 1
if ($adb) {
  $appPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\uad-ng.exe'
  New-Item $appPath -Force | Out-Null
  Set-ItemProperty $appPath -Name '(default)' -Value $exe
  Set-ItemProperty $appPath -Name 'Path' -Value $adb.DirectoryName
} else {
  Write-Warning "adb.exe not found in the adb package; UAD-ng may not find adb until the adb server is running"
}
