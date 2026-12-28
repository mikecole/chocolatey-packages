$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Definition) 'helpers.ps1')

$packageArgs = @{
  packageName    = 'XnView'
  fileType       = 'exe'
  softwareName   = 'XnView'
  url            = 'https://download.xnview.com/versions/XnView_Classic/XnView_Classic-2.52.7-win-full.exe'
  checksum       = '741bca33be3b59b27ace8ffba13f7111854a36345647b3af35a5a79539724fc9'
  checksumType   = 'sha256'
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
}
Close-XnView
Install-ChocolateyPackage @packageArgs
