$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Actual Budget is only available for 64-bit Windows.' }

$packageArgs = @{
  packageName    = 'actual-budget'
  fileType       = 'exe'
  url64bit       = 'https://github.com/actualbudget/actual/releases/download/v26.12.0/Actual-windows-x64.exe'
  checksum64     = 'd87ecfbf23f592065759a1e87ac148fad8b42fdbb0afc3375c179acdc2fd037c'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'Actual [0-9]*'
}

Install-ChocolateyPackage @packageArgs
