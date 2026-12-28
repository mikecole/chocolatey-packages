$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'CoreDNS is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'coredns'
  fileFullPath   = Join-Path $tools 'coredns.tar.gz'
  url64bit       = 'https://github.com/coredns/coredns/releases/download/v1.15.0/coredns_1.15.0_windows_amd64.tgz'
  checksum64     = '94d21843a17d13d32e8eb122b4410ef5c68c549a623cf9340896759252f940bd'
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
