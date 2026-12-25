$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'anonine-vpn'
  fileType       = 'exe'
  url            = 'https://anonine.com/downloads/anonine-4.17.exe'
  checksum       = '5e50e6311edf1652c52f9542f4020728d27abaa5be7c07dc7e307f6967c704d9'
  checksumType   = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0, 3010)
  softwareName   = 'Anonine VPN*'
}

Install-ChocolateyPackage @packageArgs
