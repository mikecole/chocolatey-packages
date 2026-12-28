$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'The Argo Workflows CLI is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'argo'
  fileFullPath   = Join-Path $tools 'argo-windows-amd64.exe.gz'
  url64bit       = 'https://github.com/argoproj/argo-workflows/releases/download/v4.1.8/argo-windows-amd64.exe.gz'
  checksum64     = '1efdbf9be1eb546da79606c47aeb7e5a44d2a3e904d35db9fb6df40de045aeca'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
Get-ChocolateyUnzip -FileFullPath $packageArgs.fileFullPath -Destination $tools -PackageName $packageArgs.packageName
Remove-Item -LiteralPath $packageArgs.fileFullPath -Force

# Use the short name on the command line
Move-Item -LiteralPath (Join-Path $tools 'argo-windows-amd64.exe') -Destination (Join-Path $tools 'argo.exe') -Force
