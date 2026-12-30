$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Nakama is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'nakama'
  fileFullPath   = Join-Path $tools 'nakama.tar.gz'
  url64bit       = 'https://github.com/heroiclabs/nakama/releases/download/v3.43.1/nakama-3.43.1-windows-amd64.tar.gz'
  checksum64     = '64efbbd93c26115603305d8c47965cdef3f749bbe2dfabf7d8ed4c1985e39899'
  checksumType64 = 'sha256'
}

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $tools -Filter '*.tar')
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $tar[0].FullName -Force

# Extra files from macOS. One of them is called ._nakama.exe, but isn't a program.
Get-ChildItem -LiteralPath $tools -Filter '._*' -Force | Remove-Item -Force
