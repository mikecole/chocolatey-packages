$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName   = 'evernote2onenote'
  unzipLocation = $toolsDir
  url           = 'https://github.com/stefankueng/EvImSync/releases/download/evernote2onenote-1.3.6/Evernote2Onenote-1.3.6.zip'
  checksum      = '9de65c52430daa89872b8cb7b2a8b82eddcc6382ae83c862bc0e1480ef7a8034'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# Don't let the command wait until the window is closed
$exe = Join-Path $toolsDir 'Evernote2Onenote.exe'
Set-Content -Path "$exe.gui" -Value ''

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Evernote2Onenote.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $toolsDir
