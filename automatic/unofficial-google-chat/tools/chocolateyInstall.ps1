$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'unofficial-google-chat'
  fileType       = 'exe'
  url64bit       = 'https://github.com/squalou/google-chat-linux/releases/download/5.39.29-2/google-chat-linux_Setup_5.39.29-2.exe'
  checksum64     = '4b624e3df26c69b379ad6df2385223cf7239667d5f9b08f43abc448c886cd08a'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'google-chat-linux*'
}

Install-ChocolateyPackage @packageArgs
