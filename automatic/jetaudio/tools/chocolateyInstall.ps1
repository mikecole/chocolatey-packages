$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'jetaudio'
  fileType       = 'exe'
  url            = 'https://www.jetaudio.com/download/5fc01426-741d-41b8-a120-d890330ec672/jetAudio/JAD8112_PLUS.exe'
  checksum       = '364899f53dc311365ade8e63ed841120ca87d0cfebde189df60111c2394e7832'
  checksumType   = 'sha256'
  silentArgs     = '-s'
  validExitCodes = @(0)
  softwareName   = 'jetAudio*'
}

Install-ChocolateyPackage @packageArgs

# The setup also closes with exit code 0 when it fails
if (-not (Get-UninstallRegistryKey -SoftwareName 'jetAudio*')) { throw 'The setup closed without installing jetAudio' }
