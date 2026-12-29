$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'ai-novel-writer'
  fileType       = 'exe'
  url64bit       = 'https://github.com/EthanYoQ/Pagekin/releases/download/v1.6.0/ai-novel-writer-setup-1.6.0.exe'
  checksum64     = 'ad66dd823a10dc9d00cb66b5a457d2758fac810bdbc381671292efab63156251'
  checksumType64 = 'sha256'
  silentArgs     = '/allusers /S'   # it would otherwise install for the current user only
  validExitCodes = @(0)
  softwareName   = '*Pagekin*'
}

Install-ChocolateyPackage @packageArgs
