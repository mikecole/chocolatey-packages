$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'edrawmind'
  fileType       = 'exe'
  url64bit       = 'https://download.wondershare.com/cbs_down/edrawmind_14.0.5_full5370.exe'
  checksum64     = '6fb8628a73d696a7d28196d1d9701986b33e93a4838d91fce611a8e495508c7d'
  checksumType64 = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\edrawmind.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = '*EdrawMind*'
}

Install-ChocolateyPackage @packageArgs
