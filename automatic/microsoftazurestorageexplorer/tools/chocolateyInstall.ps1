$ErrorActionPreference = 'Stop'
$checksum = '27cd31e5d511c3b55fb5bb25bf7a85c7584952a3f144b48dd9b53ea9a72a6022'
$url = 'https://github.com/microsoft/AzureStorageExplorer/releases/download/v1.48.0/StorageExplorer-windows-x64.exe'

$packageArgs = @{
  packageName    = 'microsoftazurestorageexplorer'
  unzipLocation  = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
  fileType       = 'exe'
  url            = $url
  silentArgs     = '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /ALLUSERS'
  validExitCodes = @(0)
  softwareName   = 'microsoftazurestorageexplorer*'
  checksum       = $checksum
  checksumType   = 'sha256'
}

Install-ChocolateyPackage @packageArgs
