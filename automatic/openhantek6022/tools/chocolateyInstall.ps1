$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has OpenHantek6022 for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$folder = Join-Path $tools 'openhantek'

$packageArgs = @{
  packageName    = 'openhantek6022'
  url64bit       = 'https://github.com/OpenHantek/OpenHantek6022/releases/download/3.4.0/openhantek_3.4.0_msvc_x64.zip'
  checksum64     = '2fd0a288319e28ae9a21d9881822704071cdde6def123979d13147b4d1aaf801'
  checksumType64 = 'sha256'
  unzipLocation  = $folder
}

# An earlier version's files must not mix with the new ones
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

Install-ChocolateyZipPackage @packageArgs
$program = Join-Path $folder 'OpenHantek.exe'
if (-not (Test-Path -LiteralPath $program)) { throw 'OpenHantek.exe not found in the download' }

# It has a window, so don't keep the terminal waiting for it
New-Item "$program.gui" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\OpenHantek6022.lnk" -TargetPath $program
