$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'jwpxp'
  unzipLocation = Join-Path $toolsDir 'JWPxp'
  url           = 'https://mijet.eludevisibility.org/JWPxp/JWPxp.zip'
  checksum      = '03458beacb95e8ba41cc6a912aa416f6ac01571a74b360047dd0611704813632'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# No shim, just a Start menu shortcut
$exe = Join-Path $packageArgs.unzipLocation 'JWPxp.exe'
if (-not (Test-Path $exe)) { throw "$exe not found in the archive" }
New-Item "$exe.ignore" -Type File -Force | Out-Null

# JWPxp saves its settings next to its exe, which only administrators can change here. Its first argument
# can be a plus sign and another folder for them. The variable is filled in when the shortcut is opened.
$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'JWPxp.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -Arguments '"+%APPDATA%"' `
  -WorkingDirectory $packageArgs.unzipLocation
