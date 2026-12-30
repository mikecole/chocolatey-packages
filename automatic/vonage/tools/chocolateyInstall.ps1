$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'vonage'
  fileType       = 'msi'
  url64bit       = 'https://s3.amazonaws.com/vbcdesktop.vonage.com/prod/win/VonageBusinessSetupPerMachine.msi%202.31.2.msi'
  checksum64     = 'b8cd905ea5b5a1adf0ad734c8bacb392c31e77673dd3b20af251dbeb3cfa8ac7'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\vonage.$env:ChocolateyPackageVersion.MsiInstall.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Vonage Business (Machine*'
}

Install-ChocolateyPackage @packageArgs
