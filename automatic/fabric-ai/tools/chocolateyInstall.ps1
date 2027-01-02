$ErrorActionPreference = 'Stop'

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'fabric-ai'
  url            = 'https://github.com/danielmiessler/Fabric/releases/download/v1.4.699/fabric_Windows_i386.zip'
  checksum       = '47d9f7326994623dff4f1638a9d6b8d375d89be1ba69d6c8d7994fd8331545a4'
  checksumType   = 'sha256'
  url64bit       = 'https://github.com/danielmiessler/Fabric/releases/download/v1.4.699/fabric_Windows_x86_64.zip'
  checksum64     = 'bdd235efbdadafb82eae15235c7cff79f6cb77d630ba41cea6bb5bb2149d4111'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
