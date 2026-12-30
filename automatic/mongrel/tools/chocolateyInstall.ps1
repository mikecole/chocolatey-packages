$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'mongrel'
  fileType       = 'msi'
  url64bit       = 'https://www.visorcraft.com/api/downloads/mongrel/d090f194-84fd-46b8-bc06-b074055960e0'
  checksum64     = '5ecbc9651f2eb6d716d72d288a27bf377186e34cf0c18e50f8c0831fd6e8a453'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\mongrel.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Mongrel'
}

Install-ChocolateyPackage @packageArgs
