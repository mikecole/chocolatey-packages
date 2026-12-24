$ErrorActionPreference = 'Stop'
. "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\helpers.ps1"

$packageArgs = @{
  packageName    = 'mediahuman-youtube-to-mp3-converter'
  fileType       = 'exe'
  url            = 'https://www.mediahuman.com/files/YouTubeToMP3.exe'
  checksum       = 'ad875fe6aef803a5c5b3106714e4d86fa5c7124b2cff26b479a7b79315264404'
  checksumType   = 'sha256'
  url64bit       = 'https://www.mediahuman.com/files/YouTubeToMP3-x64.exe'
  checksum64     = '41c0f461d6fb395fb3937fe7a0d9a305c50b1aec93efdbdc2b05d18bd077bd85'
  checksumType64 = 'sha256'
  silentArgs     = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /LOG=`"$env:TEMP\mediahuman-youtube-to-mp3-converter.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010)
  softwareName   = 'MediaHuman YouTube to MP3 Converter*'
}

Stop-YouTubeToMP3
Install-ChocolateyPackage @packageArgs

# The setup opens the app, also when it's silent
for ($i = 0; $i -lt 10 -and -not (Get-Process 'YouTubeToMP3' -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Seconds 1 }
Stop-YouTubeToMP3
