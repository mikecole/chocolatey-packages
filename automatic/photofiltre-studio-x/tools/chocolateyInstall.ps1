$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

$packageArgs = @{
  packageName    = 'photofiltre-studio-x'
  fileType       = 'exe'
  url            = 'https://www.photofiltre-studio.com/utils/pfsx-setup-fr-10.14.2.exe'
  checksum       = 'b501b5dca116b2f7aae97b678d443756fbf2daf1eaad4964eb12a8c5838ca51e'
  checksumType   = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'PhotoFiltre Studio X*'
}

Stop-PhotoFiltre
Install-ChocolateyPackage @packageArgs
