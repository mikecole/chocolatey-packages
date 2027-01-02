$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'mongrel'
  fileType       = 'msi'
  url64bit       = 'https://www.visorcraft.com/api/downloads/mongrel/e4b510f8-24c2-4d0f-8868-3f3de0c57494'
  checksum64     = '91b11e4f9f9eb03e2514b2d97d0c5419f4c369e2e059f1ea9fab98b8b42bec3f'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\mongrel.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Mongrel'
}

Install-ChocolateyPackage @packageArgs
