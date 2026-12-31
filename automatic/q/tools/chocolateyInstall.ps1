$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'q is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'q'
  fileType       = 'msi'
  url64bit       = 'https://github.com/harelba/q/releases/download/v3.1.6/q-text-as-data-3.1.6.msi'
  checksum64     = '3f2893064a83f9430d4bf951b9706835c7aa61ceaaa8a85374662b2795d0dfb9'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\q.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'q-text-as-data*'
}

Install-ChocolateyPackage @packageArgs
