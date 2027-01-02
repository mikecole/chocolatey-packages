$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has PlotJuggler for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$folder = Join-Path $tools 'plotjuggler'

$packageArgs = @{
  packageName    = 'plotjuggler'
  url64bit       = 'https://github.com/PlotJuggler/PlotJuggler/releases/download/4.2.3/PlotJuggler-4.2.3-Windows-x64-portable.zip'
  checksum64     = '44174cac7a7023c56fbd110e48dad89f5d7c232023fa9eb68b564940f733f6b8'
  checksumType64 = 'sha256'
  unzipLocation  = $folder
}

# An earlier version's files must not mix with the new ones
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

Install-ChocolateyZipPackage @packageArgs
$program = Join-Path $folder 'bin\PlotJuggler4.exe'
if (-not (Test-Path -LiteralPath $program)) { throw 'PlotJuggler4.exe not found in the download' }

# Only PlotJuggler itself gets a command. It has a window, so don't keep the terminal waiting for it
Get-ChildItem -LiteralPath $folder -Filter *.exe -Recurse | Where-Object { $_.FullName -ne $program } |
  ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
New-Item "$program.gui" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\PlotJuggler.lnk" -TargetPath $program
