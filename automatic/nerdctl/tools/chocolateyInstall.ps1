$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'nerdctl is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'nerdctl'
  fileFullPath   = Join-Path $tools 'nerdctl.tar.gz'
  url64bit       = 'https://github.com/containerd/nerdctl/releases/download/v2.4.5/nerdctl-2.4.5-windows-amd64.tar.gz'
  checksum64     = '3707555855f5c7608f300ed4e34f24e3e3da923e4d6650424dbfa81c3a940cc4'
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
