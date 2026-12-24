$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'ashampoo-burning-studio'
  fileType       = 'exe'
  url            = 'https://cdn1.ashampoo.net/public/ashglob/7110/ashampoo_burning_studio_free_24045.exe'
  checksum       = '0675137358dfa3866ff168c13f4f444897787e96ad8d9f2a881587636a40ff34'
  checksumType   = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\ashampoo-burning-studio.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Ashampoo Burning Studio FREE*'
}

Install-ChocolateyPackage @packageArgs
