$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has ArchWSL for 64-bit Windows only.' }

# Not in the package's folder: WSL puts the user's Linux system next to the program, and Chocolatey would delete that with the package
$folder = Join-Path (Get-ToolsLocation) 'ArchWSL'

$packageArgs = @{
  packageName    = 'archwsl'
  url64bit       = 'https://github.com/yuk7/ArchWSL/releases/download/26.10.14.0/Arch.zip'
  checksum64     = '9d46fc6244d25f3bc1a3ff0ed97e7bf75b1254f8c42a0ca3eccacf7a274c3360'
  checksumType64 = 'sha256'
  unzipLocation  = $folder
}

Install-ChocolateyZipPackage @packageArgs
$program = Join-Path $folder 'Arch.exe'
if (-not (Test-Path -LiteralPath $program)) { throw 'Arch.exe not found in the download' }

Install-BinFile -Name 'Arch' -Path $program
Install-ChocolateyShortcut -ShortcutFilePath "$([Environment]::GetFolderPath('CommonPrograms'))\Arch Linux (ArchWSL).lnk" -TargetPath $program
if (-not (Get-Command 'wsl.exe' -ErrorAction SilentlyContinue)) { Write-Warning 'WSL is not installed. Run "wsl --install --no-distribution" as administrator before you start Arch Linux.' }
