$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'ai-novel-writer'
  fileType       = 'exe'
  url64bit       = 'https://github.com/EthanYoQ/Pagekin/releases/download/v1.5.6/ai-novel-writer-setup-1.5.6.exe'
  checksum64     = 'fbc132c043095d1fe253805c7c5a0b6c26de0ffca35a572bcc52421d1ada7735'
  checksumType64 = 'sha256'
  silentArgs     = '/allusers /S'   # it would otherwise install for the current user only
  validExitCodes = @(0)
  softwareName   = '*Pagekin*'
}

Install-ChocolateyPackage @packageArgs
