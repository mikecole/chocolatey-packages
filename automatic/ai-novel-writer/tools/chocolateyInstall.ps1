$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'ai-novel-writer'
  fileType       = 'exe'
  url64bit       = 'https://github.com/EthanYoQ/Pagekin/releases/download/v1.6.2/ai-novel-writer-setup-1.6.2.exe'
  checksum64     = 'd20bde31e6c00433d9e2095259f6eb733d60ac35792b78699ab85c95092ddf15'
  checksumType64 = 'sha256'
  silentArgs     = '/allusers /S'   # it would otherwise install for the current user only
  validExitCodes = @(0)
  softwareName   = '*Pagekin*'
}

Install-ChocolateyPackage @packageArgs
