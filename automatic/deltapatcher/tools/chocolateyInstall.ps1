$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Delta Patcher for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'deltapatcher'
  url64bit       = 'https://github.com/marco-calautti/DeltaPatcher/releases/download/v3.1.6/windows_bin_x86_64.zip'
  checksum64     = '6fae5d8af839339a9adaf053f30d9444476ee2ca45cb0f38049f7c82ba5c01be'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# No command, just a Start menu shortcut
$program = Join-Path $tools 'DeltaPatcher.exe'
New-Item "$program.ignore" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Delta Patcher.lnk" -TargetPath $program
