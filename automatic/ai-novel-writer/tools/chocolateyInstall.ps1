$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'ai-novel-writer'
  fileType       = 'exe'
  url64bit       = 'https://github.com/EthanYoQ/Pagekin/releases/download/v1.6.1/ai-novel-writer-setup-1.6.1.exe'
  checksum64     = '4706e8f848f53288bbd4ac415c1e691d42c7b2b25648f6e815e7f565851d52b8'
  checksumType64 = 'sha256'
  silentArgs     = '/allusers /S'   # it would otherwise install for the current user only
  validExitCodes = @(0)
  softwareName   = '*Pagekin*'
}

Install-ChocolateyPackage @packageArgs
