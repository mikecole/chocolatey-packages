$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'soundux'
  fileType       = 'exe'
  url64bit       = 'https://github.com/Soundux/Soundux/releases/download/0.2.7/soundux-0.2.7-windows-setup.exe'
  checksum64     = '41f000ca73563a6218e5bed724cb6233aafd7c159dd6f58154f5b8bc61a992d0'
  checksumType64 = 'sha256'
  # The default type also downloads an audio driver, ffmpeg and youtube-dl, without checking them
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /TYPE=compact'
  validExitCodes = @(0)
  softwareName   = 'Soundux*'
}

Install-ChocolateyPackage @packageArgs
