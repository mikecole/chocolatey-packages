$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'air'
  fileFullPath   = Join-Path $tools 'air.tar.gz'
  url            = 'https://github.com/air-verse/air/releases/download/v1.68.0/air_1.68.0_windows_386.tar.gz'
  checksum       = '48706a1eeafb607ed901f89b4cd1a0b32e3a4dbe2afbab9a824166df2ba35038'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/air-verse/air/releases/download/v1.68.0/air_1.68.0_windows_amd64.tar.gz'
  checksum64     = 'f5b4a645b9c5a7656474fa7455dde62964861583616485f74cd00a4f2417eb19'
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
