$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'qsynth'
  fileType       = 'exe'
  url64bit       = 'https://sourceforge.net/projects/qsynth/files/qsynth/0.9.91/qsynth-0.9.91-1.1.win-x64-setup.exe/download'
  checksum64     = 'be2c3be9d989af1a6b0fd27e934732f14b8a38c6b27b4b8e859d30e817c79fca'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Qsynth*'
}

Install-ChocolateyPackage @packageArgs
