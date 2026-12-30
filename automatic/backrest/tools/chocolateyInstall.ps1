$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Backrest is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'backrest'
  url64bit       = 'https://github.com/garethgeorge/backrest/releases/download/v1.15.1/backrest_Windows_x86_64.zip'
  checksum64     = 'cca3a0ef3e306e39fc6089c24d94625d1231b00f21287e1524910c6187c509da'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# Backrest only works with this version of restic, and looks for it in the folder that it is started in
$resticArgs = @{
  packageName    = 'backrest'
  url64bit       = 'https://github.com/restic/restic/releases/download/v0.20.0/restic_0.20.0_windows_amd64.zip'
  checksum64     = 'bba9061c3dce081701ab353ec8cb73a78be73b71a538aad560f2d1067602b7fe'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}
Install-ChocolateyZipPackage @resticArgs
Move-Item -LiteralPath (Join-Path $tools ([IO.Path]::GetFileNameWithoutExtension($resticArgs.url64bit) + '.exe')) -Destination (Join-Path $tools 'restic.exe') -Force

# Don't make commands: restic can belong to another package, and Backrest only finds its restic through the shortcut
foreach ($file in 'backrest.exe', 'restic.exe') {
  Set-Content -LiteralPath (Join-Path $tools "$file.ignore") -Value '' -Encoding Ascii
}

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Backrest.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath (Join-Path $tools 'backrest.exe') -WorkingDirectory $tools -Description 'Backs up files with restic'
