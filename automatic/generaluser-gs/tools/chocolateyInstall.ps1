$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# The GitHub repository is the author's source for automated packaging. The URL has the commit of this version.
$packageArgs = @{
  packageName  = 'generaluser-gs'
  fileFullPath = Join-Path $toolsDir 'GeneralUser-GS.sf2'
  url          = 'https://raw.githubusercontent.com/mrbumpy409/GeneralUser-GS/97049183643d5fc5a9322a69c5b09efb667c6c3a/GeneralUser-GS.sf2'
  checksum     = '9575028c7a1f589f5770fccc8cff2734566af40cd26ed836944e9a5152688cfe'
  checksumType = 'sha256'
}

Get-ChocolateyWebFile @packageArgs
Write-Host "The SoundFont is $($packageArgs.fileFullPath)"
