$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'nymvpn'
  fileType       = 'exe'
  url64bit       = 'https://github.com/nymtech/nym-vpn-client/releases/download/nym-vpn-v2026.18.0/NymVPN_2026.18.0_x64-setup.exe'
  checksum64     = '1b31193d873156ae31884b876e9ea7aa7536e4d03f1e614c6c9ecf2e60bb2d26'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'NymVPN'
}

Install-ChocolateyPackage @packageArgs
