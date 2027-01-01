$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$installer = Join-Path $toolsDir 'PeerBlock-Setup_v1.2_r693.exe'

# The installer is in the package: see VERIFICATION.txt
$packageArgs = @{
  packageName    = 'peerblock'
  fileType       = 'exe'
  file           = $installer
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-'
  validExitCodes = @(0)
  softwareName   = 'PeerBlock*'
}

Install-ChocolateyInstallPackage @packageArgs
Remove-Item $installer -Force -ErrorAction SilentlyContinue
