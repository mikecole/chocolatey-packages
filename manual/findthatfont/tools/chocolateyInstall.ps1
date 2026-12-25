$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'findthatfont'
  fileType       = 'exe'
  url            = 'https://github.com/mlagerberg/FindThatFont-/releases/download/1.0.0/findthatfont.exe'
  checksum       = '5b85ad74b7a837afd7a077df6f0b2fff0240db8de4469e87e0c0e7faa156bc6b'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'FindThatFont!*'
}
Install-ChocolateyPackage @packageArgs
