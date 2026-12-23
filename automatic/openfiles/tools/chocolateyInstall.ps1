$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'openfiles'
  fileType       = 'exe'
  url64bit       = 'https://github.com/pansysoft/openfiles.desktop/releases/download/3.2026.1129/OpenFiles.Setup.3.2026.1129.exe'
  checksum64     = 'd678ff4ee57645b47a96ee544d2fd3a81a9e71065edc90bd32d360f09b85e6b3'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'OpenFiles*'
}

Install-ChocolateyPackage @packageArgs
