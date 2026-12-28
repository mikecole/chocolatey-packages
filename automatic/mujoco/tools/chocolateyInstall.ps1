$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'MuJoCo is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'mujoco'
  url64bit       = 'https://github.com/google-deepmind/mujoco/releases/download/4.2.0/mujoco-4.2.0-windows-x86_64.zip'
  checksum64     = '3e423ba77687a34cdca54d25db443542708c746a46373e7e0673006c699872ff'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# Only add the two apps to the command line. The other programs are examples with general names, such as compile
$bin = Join-Path $tools 'bin'
Get-ChildItem -LiteralPath $bin -Filter '*.exe' | Where-Object { $_.BaseName -notin 'simulate', 'mujoco_studio' } |
  ForEach-Object { New-Item -ItemType File -Path "$($_.FullName).ignore" -Force | Out-Null }

$programs = [Environment]::GetFolderPath('CommonPrograms')
Install-ChocolateyShortcut -ShortcutFilePath (Join-Path $programs 'MuJoCo Simulate.lnk') -TargetPath (Join-Path $bin 'simulate.exe') -WorkingDirectory (Join-Path $tools 'model')
Install-ChocolateyShortcut -ShortcutFilePath (Join-Path $programs 'MuJoCo Studio.lnk') -TargetPath (Join-Path $bin 'mujoco_studio.exe') -WorkingDirectory (Join-Path $tools 'model')
