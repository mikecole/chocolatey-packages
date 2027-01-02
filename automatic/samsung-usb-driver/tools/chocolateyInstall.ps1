$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'samsung-usb-driver'
  fileType       = 'exe'
  url            = 'https://developer.samsung.com/SDP/file/0b673b1e-0592-41ff-8ac2-db4cd5a468b2'
  checksum       = '19faaca58d4e5ff44730c968fca2217eea96779c1c52ba5d4c1af4307a80b9c1'
  checksumType   = 'sha256'
  silentArgs     = '-s -no_chk_inst_ui -quiet -force_inst'
  validExitCodes = @(0, 3010)
  softwareName   = 'Samsung USB Driver for Mobile Phones'
}

Install-ChocolateyPackage @packageArgs
