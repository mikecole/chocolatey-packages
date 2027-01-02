$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'chroma'
  fileFullPath   = Join-Path $tools 'chroma.tar.gz'
  url            = 'https://github.com/alecthomas/chroma/releases/download/v3.1.1/chroma-3.1.1-windows-386.tar.gz'
  checksum       = '7759892562e1be6d36cbe7ef0049783eb5a9ca273b4dcef52d48acb2cfc66570'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/alecthomas/chroma/releases/download/v3.1.1/chroma-3.1.1-windows-amd64.tar.gz'
  checksum64     = '3bd0c21b09a769adc21e8b5bf553b46a2b93b08314b81ef1386849eaa3dcbd75'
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
