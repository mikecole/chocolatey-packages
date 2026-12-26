$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Pano Scrobbler is only available for 64-bit Windows.' }

$silentArgs = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\pano-scrobbler.$env:ChocolateyPackageVersion.log`""
$pp = Get-PackageParameters
if ($pp['NoStartup']) { $silentArgs += ' /TASKS="dontrunonstartup"' }

$packageArgs = @{
  packageName    = 'pano-scrobbler'
  fileType       = 'exe'
  url64bit       = 'https://github.com/kawaiiDango/pano-scrobbler/releases/download/448/pano-scrobbler-windows-x64.exe'
  checksum64     = 'c3f0d6e5d6c91352cfa67557464b99e76bee94dfff9d10882a715af2276ec993'
  checksumType64 = 'sha256'
  silentArgs     = $silentArgs
  validExitCodes = @(0, 3010)
  softwareName   = 'Pano Scrobbler*'
}

Install-ChocolateyPackage @packageArgs
