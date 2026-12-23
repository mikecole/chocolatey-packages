$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'linkerd-cli'
  fileFullPath   = Join-Path $toolsDir 'linkerd.exe'
  url64bit       = 'https://github.com/linkerd/linkerd2/releases/download/edge-26.12.4/linkerd2-cli-edge-26.12.4-windows.exe'
  checksum64     = '6a971090e438b9edc944662da86904c38588eb9c92e5595ddfc45d0cf61d6176'
  checksumType64 = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
