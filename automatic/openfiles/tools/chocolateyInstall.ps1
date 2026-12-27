$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'openfiles'
  fileType       = 'exe'
  url64bit       = 'https://github.com/pansysoft/openfiles.desktop/releases/download/3.2026.1225/OpenFiles.Setup.3.2026.1225.exe'
  checksum64     = 'f02882c455d4a400a80da7092c615e5a3d530113b65073f520589c817a357f7a'
  checksumType64 = 'sha256'
  # /allusers: it would otherwise install for the current user only
  silentArgs     = '/allusers /S'
  validExitCodes = @(0)
  softwareName   = 'OpenFiles*'
}

Install-ChocolateyPackage @packageArgs
