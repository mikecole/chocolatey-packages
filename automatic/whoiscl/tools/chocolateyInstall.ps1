$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName   = 'whoiscl'
  unzipLocation = Split-Path -Parent $MyInvocation.MyCommand.Definition
  url           = 'https://www.nirsoft.net/utils/whoiscl.zip'
  checksum      = 'cb042f522ca674288655739db24b389defac0d2f05bd5d7e915aefd3068e4d85'
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs
