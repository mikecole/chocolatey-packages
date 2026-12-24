$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'mongrel'
  fileType       = 'msi'
  url64bit       = 'https://www.visorcraft.com/api/downloads/mongrel/19fac843-3722-4982-9afe-8aaf3c907659'
  checksum64     = '294d874c7055e6d1af6ae528db04feda9285d3fe8bac5ee35a916283697cf9b3'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\mongrel.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Mongrel'
}

Install-ChocolateyPackage @packageArgs
