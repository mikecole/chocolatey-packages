$ErrorActionPreference = 'Stop'

# The installer has both the 32-bit and the 64-bit version, and picks the right one
$packageArgs = @{
  packageName    = 'session-manager-plugin'
  fileType       = 'exe'
  url            = 'https://s3.amazonaws.com/session-manager-downloads/plugin/1.2.936.0/windows/SessionManagerPluginSetup.exe'
  checksum       = 'fa0c290cfbdd806db8bfa40a9fabe32a55f7ec0a0e052e8e460c2812cd1e2985'
  checksumType   = 'sha256'
  silentArgs     = "/quiet /norestart /log `"$env:TEMP\session-manager-plugin.$env:ChocolateyPackageVersion.log`""
  validExitCodes = @(0, 1641, 3010)
  softwareName   = 'Session Manager Plugin'
}

Install-ChocolateyPackage @packageArgs
