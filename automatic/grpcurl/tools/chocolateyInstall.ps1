$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'grpcurl'
  url            = 'https://github.com/fullstorydev/grpcurl/releases/download/v1.9.4/grpcurl_1.9.4_windows_x86_32.zip'
  checksum       = '5262c99be09e6ce4a90a423d1afd1e8972843acdda37213ca58862d7f57f68d7'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/fullstorydev/grpcurl/releases/download/v1.9.4/grpcurl_1.9.4_windows_x86_64.zip'
  checksum64     = '412dbe98dc6f3fddfbdc15db061768495d3b4c6ee24de998c83c36f79857680d'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
