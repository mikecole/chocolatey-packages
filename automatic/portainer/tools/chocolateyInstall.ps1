$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Portainer is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'portainer'
  fileFullPath   = Join-Path $tools 'portainer.tar.gz'
  url64bit       = 'https://github.com/portainer/portainer/releases/download/2.45.6/portainer-2.45.6-windows1809-amd64.tar.gz'
  checksum64     = 'e681b3c397e4752a7d4ed6981d41fd44703f8a370288aef41a6ef53a46ca67d3'
  checksumType64 = 'sha256'
}

# It's a .tar in a .gz, so unpack it twice
Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force
$tar = @(Get-ChildItem -LiteralPath $tools -Filter '*.tar')
if ($tar.Count -ne 1) { throw 'The download has unexpected contents' }

# Remove the web page of the previous version, because its files have different names in each version
$folder = Join-Path $tools 'portainer'
if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }
Get-ChocolateyUnzip -FileFullPath $tar[0].FullName -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $tar[0].FullName -Force

# Portainer looks for its web page in the current folder, so portainer.cmd tells it where that is
New-Item -ItemType File -Path (Join-Path $folder 'portainer.exe.ignore') -Force | Out-Null
Install-BinFile -Name 'portainer' -Path (Join-Path $tools 'portainer.cmd')
