$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Mayo is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'mayo'
  url64bit       = 'https://github.com/fougue/mayo/releases/download/v0.10.0/Mayo-0.10.0-win64-binaries.zip'
  checksum64     = '4cd2df02e0d5b113873515b0e222e9944629d432fe731537204a119c3b6d74b2'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# Use the same folder for all versions, so that pinned shortcuts keep working
$folder = Join-Path $tools 'Mayo'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
$unpacked = @(Get-ChildItem -LiteralPath $tools -Directory -Filter 'Mayo-*')
if ($unpacked.Count -ne 1) { throw 'The download has unexpected contents' }
Move-Item -LiteralPath $unpacked[0].FullName -Destination $folder

# This one has a window, so don't keep the terminal waiting for it
New-Item -ItemType File -Path (Join-Path $folder 'mayo.exe.gui') -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Mayo.lnk" -TargetPath (Join-Path $folder 'mayo.exe') -WorkingDirectory '%USERPROFILE%'
