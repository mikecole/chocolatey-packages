$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'listmonk is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'listmonk'
  fileFullPath   = Join-Path $tools 'listmonk.tar.gz'
  url64bit       = 'https://github.com/knadh/listmonk/releases/download/v6.2.0/listmonk_6.2.0_windows_amd64.tar.gz'
  checksum64     = '4c05f28d267d4e9cfb85e1ab9ba32cde50954ac5715472721a5325cd0a39880e'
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
