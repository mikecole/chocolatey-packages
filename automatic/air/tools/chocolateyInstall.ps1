$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'air'
  fileFullPath   = Join-Path $tools 'air.tar.gz'
  url            = 'https://github.com/air-verse/air/releases/download/v1.69.0/air_1.69.0_windows_386.tar.gz'
  checksum       = 'ef7ff1319232d693c89c575cc37c327fb8f333cb37778dcf14293304b8c34c93'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/air-verse/air/releases/download/v1.69.0/air_1.69.0_windows_amd64.tar.gz'
  checksum64     = '4cd9075898fb639999eeb16f453ad6f2ce92885a1bca46e086584dcbcb1cb0a9'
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
