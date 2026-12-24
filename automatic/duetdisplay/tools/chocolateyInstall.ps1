$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'duetdisplay'
  fileType       = 'exe'
  url64bit       = 'https://duetdownload.com/Windows/v4.0.560/DuetDisplay-4-0-560.exe'
  checksum64     = '834009ca33f149f4050ad9424fc4db231abe19a771c8582d2e4483040cbf5cbe'
  checksumType64 = 'sha256'
  silentArgs     = "/exenoui /exenoupdates /qn /norestart /l*v `"$env:TEMP\duetdisplay.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'Duet Display'
}

Install-ChocolateyPackage @packageArgs
