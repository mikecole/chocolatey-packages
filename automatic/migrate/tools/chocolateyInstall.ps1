$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'migrate'
  url            = 'https://github.com/golang-migrate/migrate/releases/download/v4.20.1/migrate.windows-386.zip'
  checksum       = 'dbdd250326b9875fe35a928cc1444955e50703ed56b358278ff3705d444f382b'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/golang-migrate/migrate/releases/download/v4.20.1/migrate.windows-amd64.zip'
  checksum64     = 'bf68e2fdd1c8efd3cac59c6cb4cddca51546c402e3fc616172329d7686875ce8'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
