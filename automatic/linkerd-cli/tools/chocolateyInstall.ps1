$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'linkerd-cli'
  fileFullPath   = Join-Path $toolsDir 'linkerd.exe'
  url64bit       = 'https://github.com/linkerd/linkerd2/releases/download/edge-26.12.5/linkerd2-cli-edge-26.12.5-windows.exe'
  checksum64     = '2ebe05460c0ae971ab8f9a31e7bacfac96015e1a38c9f04b2f2515e612b2060f'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
