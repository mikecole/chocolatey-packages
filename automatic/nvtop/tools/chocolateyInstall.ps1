$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'NVTOP is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'nvtop'
  fileType       = 'msi'
  url64bit       = 'https://github.com/nervosys/nvtop/releases/download/v3.3.1/nvtop-3.3.1-x64.msi'
  checksum64     = 'a48d2b0316e42d858b0be1b4ffb1391ccbeb04dd571b6fd325656597dd6d2166'
  checksumType64 = 'sha256'
  silentArgs     = "/qn /norestart /l*v `"$env:TEMP\nvtop.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'NVTOP*'
}

Install-ChocolateyPackage @packageArgs
