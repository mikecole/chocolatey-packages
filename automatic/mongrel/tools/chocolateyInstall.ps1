$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'mongrel'
  fileType       = 'msi'
  url64bit       = 'https://www.visorcraft.com/api/downloads/mongrel/373c2613-6f76-4d88-ae7b-5e72d2702784'
  checksum64     = '9e93168b6469b64a9e4b48b747ad7259c4171b3feceadf41b9dfcd1b06eaa862'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\mongrel.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Mongrel'
}

Install-ChocolateyPackage @packageArgs
