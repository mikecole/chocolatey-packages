$ErrorActionPreference = 'Stop'

if (Get-OSArchitectureWidth -Compare 32) { throw 'Medal needs 64-bit Windows' }

# The full installer, not the small one behind the website's download button, which downloads the app itself
$packageArgs = @{
  packageName    = 'medal.tv'
  fileType       = 'exe'
  url64bit       = 'https://cdn.medal.tv/production/electron/Medal-production-2652.761.1-Setup.exe'
  checksum64     = 'eb87fd83788c24d731b6f4075e9387348004769d5a11083c5959198128a3a338'
  checksumType64 = 'sha256'
  silentArgs     = '--silent'
  validExitCodes = @(0)
  softwareName   = 'Medal'
}

Install-ChocolateyPackage @packageArgs
