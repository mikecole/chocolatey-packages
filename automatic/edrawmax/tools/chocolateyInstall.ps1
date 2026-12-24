$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'edrawmax'
  fileType       = 'exe'
  url64bit       = 'https://download.wondershare.com/cbs_down/edraw-max_64bit_16.0.4_full5371.exe'
  checksum64     = '9434997aa5e77e3e4c3522bf6dafa56bb7c3b6108ad8b378f8882440d23e0296'
  checksumType64 = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\edrawmax.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = '*EdrawMax*'
}

Install-ChocolateyPackage @packageArgs
