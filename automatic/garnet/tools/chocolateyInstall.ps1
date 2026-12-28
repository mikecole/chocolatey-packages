$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'The Garnet server is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'garnet'
  url64bit       = 'https://github.com/microsoft/garnet/releases/download/v2.2.15/win-x64-based-readytorun.zip'
  checksum64     = '4edb21afc42d036b2e7feca27e982377988097428e32d0cdf300c07ca822d42a'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs

# This one only works as a Windows service, so it needs no command
Get-ChildItem -LiteralPath $tools -Filter 'Garnet.worker.exe' -Recurse | ForEach-Object {
  New-Item -ItemType File -Path "$($_.FullName).ignore" -Force | Out-Null
}
