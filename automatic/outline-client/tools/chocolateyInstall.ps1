$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'outline-client'
  fileType       = 'exe'
  # The build Outline's own updater uses on both 32- and 64-bit Windows
  url            = 'https://s3.amazonaws.com/outline-releases/client/windows/1.23.0/1/Outline-Client-ia32.exe'
  checksum       = '2829d0db8390009ec119c6879df88eb414dccc6e49af8baeaaffe6e5cee14a6c'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Outline *'
}

Install-ChocolateyPackage @packageArgs

# If the network driver or service can't be set up, the installer stops early but may still exit with 0
if (-not (Get-Service 'OutlineService' -ErrorAction SilentlyContinue)) {
  throw 'The Outline installer finished, but OutlineService is missing, so Outline would not be able to connect.'
}
