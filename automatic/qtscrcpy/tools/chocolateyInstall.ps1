$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Remove the previous version, which is in a folder with another name
Get-ChildItem -LiteralPath $tools -Directory -Filter 'QtScrcpy-win-*' | Remove-Item -Recurse -Force

$packageArgs = @{
  packageName    = 'qtscrcpy'
  url            = 'https://github.com/barry-ran/QtScrcpy/releases/download/v4.2.1/QtScrcpy-win-x86-v4.2.1.zip'
  checksum       = '8704f20ddc1718c8873f734d408078b023e2dc9b0f66a7ff1d72d7ed3edfc358'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/barry-ran/QtScrcpy/releases/download/v4.2.1/QtScrcpy-win-x64-v4.2.1.zip'
  checksum64     = '130f5c6f5d2dde1afb58775daf65060e9be007e7825f70c26c7121414f175c82'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

$folder = Get-ChildItem -LiteralPath $tools -Directory -Filter 'QtScrcpy-win-*' | Select-Object -First 1 -ExpandProperty FullName
$exe = Join-Path $folder 'QtScrcpy.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw "Did not find $exe" }

# QtScrcpy has a window; its copy of ADB is only for itself
New-Item "$exe.gui" -ItemType File -Force | Out-Null
New-Item (Join-Path $folder 'adb.exe.ignore') -ItemType File -Force | Out-Null

Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\QtScrcpy.lnk" -TargetPath $exe -WorkingDirectory $folder
