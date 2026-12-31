$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'win32yank'
  url            = 'https://github.com/equalsraf/win32yank/releases/download/v0.1.1/win32yank-x86.zip'
  checksum       = '820274883786affd19ec180392e3a32c1acfbe5dbf9daff2f90fad78d56aab86'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/equalsraf/win32yank/releases/download/v0.1.1/win32yank-x64.zip'
  checksum64     = '247c9a05b94387a884b49d3db13f806b1677dfc38020f955f719be6902260cd6'
  checksumType64 = 'sha256'
  unzipLocation  = Split-Path -Parent $MyInvocation.MyCommand.Definition
}

Install-ChocolateyZipPackage @packageArgs
