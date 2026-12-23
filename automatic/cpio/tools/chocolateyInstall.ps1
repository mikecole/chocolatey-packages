$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The program
$packageArgs = @{
  packageName   = 'cpio'
  unzipLocation = $toolsDir
  url           = 'https://downloads.sourceforge.net/project/gnuwin32/cpio/2.6-2/cpio-2.6-2-bin.zip'
  checksum      = '2750174020c920df6a90ee1d55bdaf0a831dd3f41229252fbcb66d32bf39283b' # program
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @packageArgs

# The libraries that it needs
$libraryArgs = @{
  packageName   = 'cpio-libraries'
  unzipLocation = $toolsDir
  url           = 'https://downloads.sourceforge.net/project/gnuwin32/cpio/2.6-2/cpio-2.6-2-dep.zip'
  checksum      = 'a96361ee373897f1ca8920805683a7d03d6cdf7f3abf4ed02d47dac766006893' # libraries
  checksumType  = 'sha256'
}

Install-ChocolateyZipPackage @libraryArgs
