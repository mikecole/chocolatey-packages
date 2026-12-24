$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'sejdapdfeditor'
  fileType       = 'msi'
  url64bit       = 'https://downloads.sejda-cdn.com/sejda-desktop_7.10.2_x64.msi'
  checksum64     = '54abc225851a766977dd7787cc9d37fd37a8e049f3b6c1bd43b30613d9c99e03'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\sejdapdfeditor.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Sejda PDF Desktop'
}

Install-ChocolateyPackage @packageArgs
