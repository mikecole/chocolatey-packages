$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Raspirus is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'raspirus'
  fileType       = 'msi'
  url64bit       = 'https://github.com/Raspirus/raspirus/releases/download/v2.2.0/raspirus_2.2.0_x64_en-US.msi'
  checksum64     = 'bd0d7d0c77239feef994f0763bc834ea1d5e1ed75bda188bba1f6d9c00876550'
  checksumType64 = 'sha256'
  silentArgs     = '/qn /norestart'
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Raspirus*'
}

Install-ChocolateyPackage @packageArgs
