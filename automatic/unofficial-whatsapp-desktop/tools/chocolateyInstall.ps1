$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$appDir = Join-Path $toolsDir 'WhatsApp'

# Don't leave files of an older version behind when installing again
Remove-Item -LiteralPath $appDir -Recurse -Force -ErrorAction SilentlyContinue

$packageArgs = @{
  packageName    = 'unofficial-whatsapp-desktop'
  unzipLocation  = $appDir
  url64bit       = 'https://github.com/oOthkOo/whatsapp-desktop/releases/download/v0.5.4/WhatsApp-win32-x64.zip'
  checksum64     = '6dc5a1193f9f4b22a211a1e15ce7430e787d9b91562b81abff73935dffb45723'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

$exe = Join-Path $appDir 'WhatsApp.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw "$exe not found in the archive" }
New-Item "$exe.ignore" -ItemType File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'WhatsApp Desktop (unofficial).lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $appDir
