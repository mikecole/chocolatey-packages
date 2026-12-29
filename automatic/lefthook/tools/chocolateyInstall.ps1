$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'lefthook'
  fileFullPath   = Join-Path $tools 'lefthook.gz'
  url            = 'https://github.com/evilmartians/lefthook/releases/download/v2.3.3/lefthook_2.3.3_Windows_i386.gz'
  checksum       = '2cdf82377f07c3e676eae92026b8022d016f4e1833b1131dce023f1bee7f24c6'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/evilmartians/lefthook/releases/download/v2.3.3/lefthook_2.3.3_Windows_x86_64.gz'
  checksum64     = 'a6fccfa540d661f9e7f494fb547e37a432de717045d800fd802ddfc29ee113b9'
  checksumType64 = 'sha256'
}

$unpacked = Join-Path $tools 'unpacked'
if (Test-Path -LiteralPath $unpacked) { Remove-Item -LiteralPath $unpacked -Recurse -Force }

# It's a single program in a .gz
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $unpacked -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$program = @(Get-ChildItem -LiteralPath $unpacked -File)
if ($program.Count -ne 1) { throw 'The download has unexpected contents' }
Move-Item -LiteralPath $program[0].FullName -Destination (Join-Path $tools 'lefthook.exe') -Force
Remove-Item -LiteralPath $unpacked -Recurse -Force
