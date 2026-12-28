$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'websocketd'
  url            = 'https://github.com/joewalnes/websocketd/releases/download/v0.4.1/websocketd-0.4.1-windows_386.zip'
  checksum       = 'f2a5f48d38ff5901722409ec8e978f3baf28cbc0f425403fddc1ff1325ee93bd'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/joewalnes/websocketd/releases/download/v0.4.1/websocketd-0.4.1-windows_amd64.zip'
  checksum64     = 'ae73e3711dfe2db54af04f2458ea6a397e5ffc566aaae5ab59e3bf1eaac1d555'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
