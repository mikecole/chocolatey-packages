$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'whocrashed'
  fileType       = 'exe'
  url            = 'https://www.resplendence.com/download/whocrashedSetup.exe'
  checksum       = '057050931eebb9fba355bafb55e1b3ab7fe39e2975fa446371d118eb594f679f'
  checksumType   = 'sha256'
  silentArgs     = '/VERYSILENT /NORESTART'
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'WhoCrashed*'
}

Install-ChocolateyPackage @packageArgs
