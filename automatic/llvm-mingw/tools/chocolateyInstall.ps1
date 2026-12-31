$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'llvm-mingw is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition
$folder = Join-Path $tools 'llvm-mingw'
$unpacked = Join-Path $tools 'unpacked'

$packageArgs = @{
  packageName    = 'llvm-mingw'
  url64bit       = 'https://github.com/mstorsjo/llvm-mingw/releases/download/20261215/llvm-mingw-20261215-ucrt-x86_64.zip'
  checksum64     = '3a8a99a53ba23f48e8f9c41214e3170a97aeb1b0b7d9dd2eb4e2c514669a2797'
  checksumType64 = 'sha256'
  unzipLocation  = $unpacked
}

# An earlier version's files must not mix with the new ones
$folder, $unpacked | ForEach-Object { if (Test-Path -LiteralPath $_) { Remove-Item -LiteralPath $_ -Recurse -Force } }

Install-ChocolateyZipPackage @packageArgs

# The folder in the zip has the date in its name. Use one that stays the same, because it goes in the PATH
$content = @(Get-ChildItem -LiteralPath $unpacked -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'bin\clang.exe') })
if ($content.Count -ne 1) { throw 'bin\clang.exe not found in the zip' }
Move-Item -LiteralPath $content[0].FullName -Destination $folder
Remove-Item -LiteralPath $unpacked -Recurse -Force

# The commands work through the PATH, because the compiler looks for its files next to the program
Get-ChildItem -LiteralPath $folder -Filter *.exe -Recurse | ForEach-Object { New-Item "$($_.FullName).ignore" -ItemType File -Force | Out-Null }
Install-ChocolateyPath -PathToInstall (Join-Path $folder 'bin') -PathType Machine
