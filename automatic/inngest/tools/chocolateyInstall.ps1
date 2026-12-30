$ErrorActionPreference = 'Stop'

if ((Get-OSArchitectureWidth) -ne 64 -or $env:ChocolateyForceX86) { throw 'Inngest is only available for 64-bit Windows.' }

$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

$packageArgs = @{
  packageName    = 'inngest'
  url64bit       = 'https://github.com/inngest/inngest/releases/download/v1.60.0/inngest_1.60.0_windows_amd64.zip'
  checksum64     = '74ab2dde20f02d8882087fa5968f48259c8e9433dd8898742230d91df6440731'
  checksumType64 = 'sha256'
  unzipLocation  = $tools
}

Install-ChocolateyZipPackage @packageArgs
