$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'circe'
  fileType       = 'exe'
  url            = 'https://www.ign.fr/publications-de-l-ign/Geodesie/exe/circe/Install_circe_V550_service-public.exe'
  checksum       = '5fb04a74b0cf0e429b71009c0894dc4c893da91b7cda8d9a8e5361f00f302daf'
  checksumType   = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\circe.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Circ*'
}

Install-ChocolateyPackage @packageArgs
