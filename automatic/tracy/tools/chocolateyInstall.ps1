$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Tracy is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'tracy'
  url64bit       = 'https://github.com/wolfpld/tracy/releases/download/v0.15.1/windows-0.15.1.zip'
  checksum64     = '1fd17683dc6b3abe9fab5c61fb9a65d1b752ba642eab4c47fa4096bac9ef6443'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# This one has a window, so don't keep the terminal waiting for it
New-Item -ItemType File -Path (Join-Path $tools 'tracy-profiler.exe.gui') -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Tracy.lnk" -TargetPath (Join-Path $tools 'tracy-profiler.exe') -WorkingDirectory '%USERPROFILE%'
