$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Actual Budget is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'actual-budget'
  fileType       = 'exe'
  url64bit       = 'https://github.com/actualbudget/actual/releases/download/v27.1.0/Actual-windows-x64.exe'
  checksum64     = '919aa96e1b7375eecabaa93a9fe6d2bec10956e53089bf14f98317a11c44d9aa'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Actual [0-9]*'
}

Install-ChocolateyPackage @packageArgs
