$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'securesafe'
  fileType       = 'exe'
  url64bit       = 'https://app.securesafe.com/app/download/SecureSafe-Files-1.1.3.exe'
  checksum64     = '6e8973d442dc93e19e7b62f581fcbbfbeca4830cb9c0b8c1859b533f85cadc76'
  checksumType64 = 'sha256'
  silentArgs     = '/S'
  validExitCodes = @(0)
  softwareName   = 'SecureSafe Files*'
}

Install-ChocolateyPackage @packageArgs
