$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Redot for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$folder = Join-Path $tools 'redot'

$packageArgs = @{
  packageName    = 'redot-engine'
  url64bit       = 'https://github.com/Redot-Engine/redot-engine/releases/download/redot-26.3-stable/Redot_v26.3-stable_windows_win64.zip'
  checksum64     = '2c6c7b4e96a88ca44eb413d9a5d43b8468b60a346c2448854c1a0c6bc9baab76'
  checksumType64 = 'sha256'
  unzipLocation  = $folder
}

# An earlier version's files must not mix with the new ones
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

Install-ChocolateyZipPackage @packageArgs

# The names in the archive are long and can change. The console program starts the one with the same name without .console
$console = @(Get-ChildItem -LiteralPath $folder -Filter '*.console.exe')
$editor = @(Get-ChildItem -LiteralPath $folder -Filter '*.exe' | Where-Object { $_.Name -notlike '*.console.exe' })
if ($console.Count -ne 1 -or $editor.Count -ne 1) { throw 'The download has unexpected contents' }
Rename-Item -LiteralPath $editor[0].FullName -NewName 'redot.exe'
Rename-Item -LiteralPath $console[0].FullName -NewName 'redot.console.exe'

$program = Join-Path $folder 'redot.exe'
New-Item "$program.ignore" -ItemType File -Force | Out-Null
New-Item (Join-Path $folder 'redot.console.exe.ignore') -ItemType File -Force | Out-Null
Install-BinFile -Name 'redot' -Path $program -UseStart
Install-BinFile -Name 'redot-console' -Path (Join-Path $folder 'redot.console.exe')
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Redot Engine.lnk" -TargetPath $program
