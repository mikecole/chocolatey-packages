$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'puttie'
  unzipLocation  = Join-Path $toolsDir 'unpacked'
  url64bit       = 'https://github.com/lalbornoz/PuTTie/releases/download/PuTTie-registry-Release-7604753a/PuTTie-registry-Release-7604753a.zip'
  checksum64     = 'cc8746001cc3a8444c7a730e359ab0ebe6d3d5a26b213a9ab8786de2368e7362'
  checksumType64 = 'sha256'
}
if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'PuTTie is only available for 64-bit Windows.' }

# The archive has one folder, named after the build. Move it, so that the shortcut's target stays the same.
$app = Join-Path $toolsDir 'PuTTie'
$app, $packageArgs.unzipLocation | ForEach-Object { if (Test-Path $_) { Remove-Item $_ -Recurse -Force } }
Install-ChocolateyZipPackage @packageArgs
$folder = Get-ChildItem $packageArgs.unzipLocation -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'puttie.exe') } | Select-Object -First 1
if (-not $folder) { throw 'puttie.exe not found in the archive' }
Move-Item $folder.FullName $app
Remove-Item $packageArgs.unzipLocation -Recurse -Force

# A command for PuTTie only: the others, such as plink and pscp, have the same names as PuTTY's
$exe = Join-Path $app 'puttie.exe'
Get-ChildItem $app -Filter '*.exe' | Where-Object { $_.FullName -ne $exe } | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
New-Item "$exe.gui" -ItemType File -Force | Out-Null

$shortcut = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'PuTTie.lnk'
Install-ChocolateyShortcut -ShortcutFilePath $shortcut -TargetPath $exe
