$ErrorActionPreference = 'Stop'

$key = Get-UninstallRegistryKey -SoftwareName 'PeerBlock*' | Select-Object -First 1
if (-not $key) {
  Write-Warning 'PeerBlock is already uninstalled'
  return
}

$packageArgs = @{
  packageName    = 'peerblock'
  fileType       = 'exe'
  file           = $key.UninstallString.Trim('"')
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART'
  validExitCodes = @(0)
}

Uninstall-ChocolateyPackage @packageArgs
