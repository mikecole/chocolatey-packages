$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'frameview'
  fileType       = 'exe'
  url64bit       = 'https://images.nvidia.com/content/geforce/technologies/frameview/FrameView_2.0/FrameViewSetup.exe'
  checksum64     = '49f2cc4b37aa4e940bd0c30bf6ed686c5ea8a459723e67e3234be596483df646'
  checksumType64 = 'sha256'
  silentArgs     = '-s -noreboot'
  validExitCodes = @(0, 1, 3010)
  softwareName   = 'NVIDIA FrameView*'
}

Install-ChocolateyPackage @packageArgs
