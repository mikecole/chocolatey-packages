$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'This package has Impactor for 64-bit Windows only.' }

# The installer can't replace a running app
$running = Get-Process plumeimpactor -ErrorAction SilentlyContinue
if ($running) {
  Write-Warning 'Closing Impactor.'
  $running | Stop-Process -Force
  $running | Wait-Process -Timeout 15 -ErrorAction SilentlyContinue
}

$packageArgs = @{
  packageName    = 'impactor'
  fileType       = 'exe'
  url64bit       = 'https://github.com/claration/Impactor/releases/download/v2.7.3/Impactor-windows-x86_64-setup.exe'
  checksum64     = 'de613119727e4126da12d1bb73e3649092fb326ee3efa8fe71266d15376950cf'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'PlumeImpactor'
}

Install-ChocolateyPackage @packageArgs
