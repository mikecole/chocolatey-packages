$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'dragit'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/sireliah/dragit/releases/download/v1.0.0/dragit_v1.0.0_windows_x64.zip'
  checksum64     = '616cb21073dd0f5c5c7fe37a4114b924075380daecdfaac2bb9f81aba0660470'
  checksumType64 = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# GTK finds its schemas and icons in the share folder next to bin, so keep the zip's layout
$binDir = Join-Path $toolsDir 'dragit\bin'
$exe = Join-Path $binDir 'dragit.exe'
if (-not (Test-Path $exe)) { throw "dragit.exe not found in the downloaded zip" }

# A GUI app: no shim, just a Start menu shortcut. The other exes are GTK's own helpers.
Get-ChildItem $toolsDir -Recurse -Filter '*.exe' | ForEach-Object {
  New-Item "$($_.FullName).ignore" -Type File -Force | Out-Null
}

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'Dragit.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe -WorkingDirectory $binDir
