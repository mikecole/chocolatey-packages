$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Final2x for 64-bit Windows only.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$folder = Join-Path $tools 'final2x'

$packageArgs = @{
  packageName    = 'final2x'
  url64bit       = 'https://github.com/EutropicAI/Final2x/releases/download/v4.1.0/Final2x-windows-x64-unpacked.7z'
  checksum64     = 'dd198f3df1c7f34d5694696f56b111bcff1e21c7359597a2c26a62959191352c'
  checksumType64 = 'sha256'
  unzipLocation  = $folder
}

# An earlier version's files must not mix with the new ones
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }

Install-ChocolateyZipPackage @packageArgs
$program = Join-Path $folder 'Final2x.exe'
if (-not (Test-Path -LiteralPath $program)) { throw 'Final2x.exe not found in the download' }

# The download is about 2 GB, so don't leave it in the temporary folder
Remove-Item (Join-Path $env:TEMP "chocolatey\final2x\$env:ChocolateyPackageVersion\Final2x-windows-x64-unpacked.7z") -Force -ErrorAction SilentlyContinue

# Only Final2x itself gets a command. It has a window, so don't keep the terminal waiting for it
Get-ChildItem -LiteralPath $folder -Filter *.exe -Recurse | Where-Object { $_.FullName -ne $program } |
  ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
New-Item "$program.gui" -ItemType File -Force | Out-Null
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Final2x.lnk" -TargetPath $program
