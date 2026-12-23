$ErrorActionPreference = 'Stop'

# Each release has its own asset address, so this file doesn't change when a new version comes out
$packageArgs = @{
  packageName    = 'cap'
  fileType       = 'exe'
  url64bit       = 'https://cdn.crabnebula.app/asset/01M9R1RMG862NX0XWE7WR9399X'
  checksum64     = '77f0b5de95efb23d38b27453eb356172469c601aad5d7fa7b9e05cf94813b818'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Cap'
}

Install-ChocolateyPackage @packageArgs
