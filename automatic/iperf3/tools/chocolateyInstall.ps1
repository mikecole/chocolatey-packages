$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The old package had no script to stop a running server before an update
Get-Process iperf3 -ErrorAction SilentlyContinue |
  Where-Object { $_.Path -like "$toolsDir\*" } |
  Stop-Process -Force -ErrorAction SilentlyContinue

$packageArgs = @{
  packageName    = 'iperf3'
  unzipLocation  = $toolsDir
  url64bit       = 'https://github.com/ar51an/iperf3-win-builds/releases/download/3.22.2/iperf-3.22.2-win64.zip'
  checksum64     = '9f72d0526ce9c8768a3ec5b3fc2e6ed4ec2a45412c5522a9e267941d429c25af'
  checksumType64 = 'sha256'
}
Install-ChocolateyZipPackage @packageArgs
