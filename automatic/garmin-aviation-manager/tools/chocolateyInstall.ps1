$ErrorActionPreference = 'Stop'

$packageArgs = @{
  packageName    = 'garmin-aviation-manager'
  fileType       = 'exe'
  url64bit       = 'https://static.garmin.com/apps/fly/files/desktop/win/electron/channels/2024/garminAvnDbManagerSetup_26.11.17.exe'
  checksum64     = '9a12b06d75c330204919677d57fa53b31025a0d7020b54822993b933c895c861'
  checksumType64 = 'sha256'
  silentArgs     = "/quiet /norestart /log `"$env:TEMP\garmin-aviation-manager.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 3010, 1641)
  softwareName   = 'Garmin Aviation Database Manager*'
}

Install-ChocolateyPackage @packageArgs
