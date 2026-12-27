$ErrorActionPreference = 'Stop'

$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$packageArgs = @{
  packageName    = 'winlibs'
  url            = 'https://github.com/brechtsanders/winlibs_mingw/releases/download/16.2.0posix-23.1.3-14.0.0-ucrt-r3/winlibs-i686-posix-dwarf-gcc-16.2.0-llvm-23.1.3-mingw-w64ucrt-14.0.0-r3.7z'
  checksum       = '0d97053aa3de948f925ef1217331bd6f4683bc7bcaba1cda6fec3d7b89210f22'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/brechtsanders/winlibs_mingw/releases/download/16.2.0posix-23.1.3-14.0.0-ucrt-r3/winlibs-x86_64-posix-seh-gcc-16.2.0-llvm-23.1.3-mingw-w64ucrt-14.0.0-r3.7z'
  checksum64     = '122a0693808e426336ccf876434a26071c1780b6d1a50f544f54097409c35bf6'
  checksumType64 = 'sha256'
  unzipLocation  = $toolsDir
}
Install-ChocolateyZipPackage @packageArgs

$folder = if ((Get-OSArchitectureWidth) -eq 64 -and -not $env:ChocolateyForceX86) { 'mingw64' } else { 'mingw32' }

# The compilers have to run from their own folder, so that goes into PATH, and Chocolatey makes no commands for them
Get-ChildItem (Join-Path $toolsDir $folder) -Filter *.exe -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyPath -PathToInstall (Join-Path $toolsDir "$folder\bin") -PathType 'Machine'
